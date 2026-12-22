# Plan: fase 2, sub-proyecto 2 (menú Inicio estilo Windows 7)

> **Avance (2026-12-06, sesión 003):** Tareas 1–3 hechas (commits `6bb0f6f`, `fb079da`, `b56f5a1`). Tarea 4: paso 1 hecho (script escrito, con el parche de `StartMenuL10N.ini` ya incluido), paso 2 (revisión adversaria) en curso. Tareas 5 y 6: `settings.xml`, sección 6 de `install.ps1` y `test-menu.ps1` escritos, sin probar ni commit. Detalle y datos verificados: `../handoff/handoff-003-menu-inicio.md`.

> **Para quien ejecute:** tareas en orden, casillas `- [ ]`. Spec: `2026-12-06-fase2-design.md`, sección 2 (con su
> «Detalle aprobado»). Fuentes: `../sources/investigacion-openshell-win7.md`, `../sources/auditoria-openshell.md`,
> `../sources/investigacion-boton-inicio.md`, `../sources/auditoria-aero-peek.md`. Código de Open-Shell citado:
> tag `v4.4.198` (commit `b2070640`). Los bloques precedidos por «Archivo:» son el contenido inicial de ese archivo.

**Meta:** que la tecla Win y el clic en el bloque naranja abran un menú Open-Shell estilo Windows 7 con skin LCARS,
con el botón rotulado «01 ACCESS», menú contextual clásico y Aero Peek, dentro del presupuesto.

**Arquitectura:** `tools/make_menu_art.py` dibuja el arte (PNG) → `openshell/build-skin.ps1` lo compila con
`openshell/skin/skin.txt` en `openshell/LCARS.skin7` (DLL de solo recursos, versionado) → `tools/install-openshell.ps1`
(elevado, **un UAC**) instala Open-Shell, apaga su chequeo, lo fija, copia la skin (y deja ese archivo escribible por el
usuario para recompilar sin UAC), parchea `Menu.Shutdown` y corre `windhawk/install-mods.ps1` → `install.ps1` (sin
admin) importa `openshell/settings.xml`, pone el menú contextual clásico y Peek y arranca `StartMenu.exe` fuera del
árbol de la sesión → `tools/test-menu.ps1` lo prueba.

**Herramientas:** Python 3.12 + Pillow 12.2 (ya instalado; solo para regenerar el arte), `windres` 2.40 + `gcc` 13.1
de Strawberry, PowerShell 5.1, winget.

## Restricciones globales (de la spec)
- Toda la capa ≤ **40 MB de memoria privada** y < **1 % de CPU** en 60 s de reposo (`tools/medir.ps1`).
- Terceros auditados y fijados: Open-Shell **4.4.198** (sha256 `a4d2d4459de55b5e962ba2a14f7bb794170511649138173dfa72949837b48c3f`,
  solo `ADDLOCAL=StartMenu`, `Update=0` en HKLM, `winget pin`); `taskbar-show-desktop-button-aero-peek` **1.0.2**
  (DLL `e8a30ab9…28431`, `hoverDelay=500` explícito).
- `CustomTaskbar=0`, `EnableStartButton=0`; no combinar con `start-button-replacer` ni `taskbar-start-button-position`.
- Publicable: arte original, nada derivado de las skins incluidas (cláusula de *assets*), nada de Paramount.
- Animación: ninguna en el menú (`MainMenuAnimation` = None).
- Procesos que deben sobrevivir a la sesión se lanzan con `Win32_Process.Create` (T120).
- Antes de un UAC, reiniciar el Explorador o capturar: comprobar que Alonso no está jugando (`pausar-ui-si-juega`).
- Código y README en inglés; `context/` en español. Commits sin firma de Claude; push solo `git push queue main:lcars`.

## Desviación respecto de la spec (anotar en `decisions/log.md` al ejecutar la Tarea 2)
La spec decía «skin compilada una vez que lee el arte del repo (`OPTION_IMAGE`)». Se cambia por **arte embebido en
el DLL** + el archivo `LCARS.skin7` instalado **escribible por el usuario** (`icacls`, en el mismo UAC): recompilar y
copiar no pide administrador, y los ajustes no llevan rutas absolutas del repo. Open-Shell carga la skin como datos
(`LOAD_LIBRARY_AS_DATAFILE|AS_IMAGE_RESOURCE`, `SkinManager.cpp:3137`): no ejecuta código del archivo.

---

### Tarea 1: arte del menú y rótulo del botón

**Archivos:** crear `tools/make_menu_art.py`; genera `openshell/skin/{main,main3,sel1,split1,sel2,split2,sep,shutdown,title}.png`
y `windhawk/assets/start-01-access-v1.png`.

**Interfaces:** produce los PNG con los nombres de arriba; `SLICES` (cortes de `main`/`main3`) y `PILL` = 12 deben
coincidir con `skin.txt` (Tarea 2): `main` 6×3 = `174,1,4,4,1,24` / `84,1,196`; `main3` 3×3 = `174,1,24` / `84,1,196`;
píldoras `12,1,12`; partidas `12,1,4,4,1,12`; separador `4,1,4`; `title` de 28 px de alto.

- [ ] **Paso 1: escribir el generador con su `--selftest`.**

Archivo: `tools/make_menu_art.py`
```python
"""Draw the LCARS art for the Open-Shell skin and the taskbar Start label (original art; Pillow + the repo's Antonio).

    python tools/make_menu_art.py             # writes openshell/skin/*.png and windhawk/assets/start-01-access-v1.png
    python tools/make_menu_art.py --selftest  # checks sizes, slices and key pixels; writes nothing
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SKIN = ROOT / "openshell" / "skin"
LABEL = ROOT / "windhawk" / "assets" / "start-01-access-v1.png"
FONT = ROOT / "rainmeter" / "LCARS" / "@Resources" / "Fonts" / "Antonio-VariableFont_wght.ttf"

# Palette: rainmeter/LCARS/@Resources/Variables.inc. Geometry: the frame's elbow radii (R = 2 * RI).
CARROT, GOLD, PEACH, LILAC, BELL, ROSE = "#FF9933", "#FFCC66", "#FF9966", "#CC99CC", "#9999CC", "#CC6666"
TEXT, BLACK = "#FF9900", "#000000"
CLEAR = (0, 0, 0, 0)
BAND, BAR, R, RI, GAP = 150, 28, 40, 20, 4
TOP = 84                                    # top slice: bar, inner elbow and the elbow's code
BLOCK = 60                                  # height of each numbered block above the taskbar
BLOCKS = [(GOLD, "05-1984"), (LILAC, "06-2251"), (PEACH, "07-0313")]
BOTTOM = len(BLOCKS) * (BLOCK + GAP) + GAP  # bottom slice
CAP = 24                                    # rounded end of the top bar
LEFT = BAND + RI + GAP                      # first x slice: band + inner elbow
SLICES = {                                  # (x slices, y slices), as written in openshell/skin/skin.txt
    "main": ([LEFT, 1, 4, 4, 1, CAP], [TOP, 1, BOTTOM]),
    "main3": ([LEFT, 1, CAP], [TOP, 1, BOTTOM]),
}
PILL = 12                                   # pill corner radius = its corner slice
SS = 4                                      # supersampling factor for smooth curves


def font(px):
    f = ImageFont.truetype(str(FONT), px)
    f.set_variation_by_name("SemiBold")
    return f


def box(x0, y0, x1, y1):
    """Supersampled box for [x0, x1) x [y0, y1) (Pillow boxes are inclusive)."""
    return [x0 * SS, y0 * SS, x1 * SS - 1, y1 * SS - 1]


def canvas(w, h, fill=CLEAR):
    img = Image.new("RGBA", (w * SS, h * SS), fill)
    return img, ImageDraw.Draw(img)


def finish(img):
    # BOX averages each SS x SS block only: edges on pixel boundaries (the 1 px stretched rows) stay clean.
    return img.resize((img.width // SS, img.height // SS), Image.BOX)


def label(img, text, right, bottom, px, color=BLACK):
    """Right- and bottom-aligned text at final scale, like the codes on the launcher column."""
    d = ImageDraw.Draw(img)
    f = font(px)
    _, _, r, b = d.textbbox((0, 0), text, font=f)
    d.text((right - r, bottom - b), text, font=f, fill=color)


def main_bitmap(name):
    """Menu background: elbow (band + top bar) at the top-left, numbered blocks above the taskbar, rounded bar end."""
    xs, ys = SLICES[name]
    w, h = sum(xs), sum(ys)
    elbow_bottom = h - BOTTOM
    img, d = canvas(w, h, BLACK)
    d.rectangle(box(0, 0, R, R), fill=CLEAR)                                        # outside the outer curve
    d.pieslice(box(0, 0, 2 * R, 2 * R), 180, 270, fill=CARROT)                      # outer curve
    d.rectangle(box(0, R, BAND, elbow_bottom), fill=CARROT)                         # band
    d.rectangle(box(R, 0, BAND, R), fill=CARROT)                                    # band, beside the curve
    d.rectangle(box(R, 0, w - CAP, BAR), fill=CARROT)                               # bar
    d.rectangle(box(BAND, BAR, BAND + RI, BAR + RI), fill=CARROT)                   # inner corner...
    d.pieslice(box(BAND, BAR, BAND + 2 * RI, BAR + 2 * RI), 180, 270, fill=BLACK)   # ...made concave
    d.rectangle(box(w - CAP, 0, w, BAR), fill=CLEAR)
    d.rounded_rectangle(box(w - CAP - BAR, 0, w, BAR), radius=BAR // 2 * SS, fill=CARROT)  # bar end
    y = elbow_bottom + GAP
    for color, _ in BLOCKS:
        d.rectangle(box(0, y, BAND, y + BLOCK), fill=color)
        y += BLOCK + GAP
    img = finish(img)
    label(img, "04-1047", BAND - 6, TOP - 6, 20)
    y = elbow_bottom + GAP
    for _, text in BLOCKS:
        label(img, text, BAND - 6, y + BLOCK - 4, 20)
        y += BLOCK + GAP
    return img


def pill(color):
    n = 2 * PILL + 1
    img, d = canvas(n, n)
    d.rounded_rectangle(box(0, 0, n, n), radius=PILL * SS, fill=color)
    return finish(img)


def split_pill(color):
    """Action part and arrow part, 4 px apart (slices PILL,1,4,4,1,PILL)."""
    w, h = 2 * PILL + 10, 2 * PILL + 1
    img, d = canvas(w, h)
    d.rounded_rectangle(box(0, 0, PILL + 3, h), radius=PILL * SS, fill=color, corners=(True, False, False, True))
    d.rounded_rectangle(box(PILL + 7, 0, w, h), radius=PILL * SS, fill=color, corners=(False, True, True, False))
    return finish(img)


def separator():
    img, d = canvas(9, 8)
    d.rectangle(box(0, 2, 9, 6), fill=BELL)
    return finish(img)


def title(text="LIBRARY COMPUTER", px=26, pad=8):
    """Title in a gap of the top bar: orange text on black, as tall as the bar."""
    f = font(px)
    l, t, r, b = ImageDraw.Draw(Image.new("RGBA", (1, 1))).textbbox((0, 0), text, font=f)
    img = Image.new("RGBA", (r - l + 2 * pad, BAR), BLACK)
    ImageDraw.Draw(img).text((pad - l, (BAR - (b - t)) // 2 - t), text, font=f, fill=TEXT)
    return img


def start_label():
    """'01 ACCESS' for the taskbar Start button: black on transparent, over the orange block (150 x 56)."""
    img = Image.new("RGBA", (BAND, 56), CLEAR)
    label(img, "01 ACCESS", BAND - 6, 56 - 6, 22)
    return img


IMAGES = {
    "main": lambda: main_bitmap("main"),
    "main3": lambda: main_bitmap("main3"),
    "sel1": lambda: pill(GOLD),
    "split1": lambda: split_pill(GOLD),
    "sel2": lambda: pill(LILAC),
    "split2": lambda: split_pill(LILAC),
    "sep": separator,
    "shutdown": lambda: split_pill(ROSE),
    "title": title,
}


def selftest():
    imgs = {name: make() for name, make in IMAGES.items()}
    carrot = (0xFF, 0x99, 0x33)
    for name, (xs, ys) in SLICES.items():
        im = imgs[name]
        assert im.size == (sum(xs), sum(ys)), (name, im.size)
        assert im.getpixel((0, 0))[3] == 0, (name, "outer elbow corner must be transparent")
        assert im.getpixel((sum(xs) - 1, 0))[3] == 0, (name, "bar end corner must be transparent")
        assert im.getpixel((BAND // 2, TOP))[:3] == carrot, (name, "band on the stretched row")
        assert im.getpixel((LEFT, TOP)) == (0, 0, 0, 255), (name, "menu body must be opaque black")
        assert im.getpixel((BAND + 2, BAR + 2))[:3] == carrot, (name, "inner elbow corner")
    for name in ("sel1", "sel2"):
        im = imgs[name]
        assert im.size == (2 * PILL + 1, 2 * PILL + 1) and im.getpixel((0, 0))[3] == 0, name
        assert im.getpixel((PILL, PILL))[3] == 255, name
    for name in ("split1", "split2", "shutdown"):
        im = imgs[name]
        assert im.size == (2 * PILL + 10, 2 * PILL + 1) and im.getpixel((PILL + 5, PILL))[3] == 0, name
    assert imgs["title"].height == BAR
    assert start_label().size == (BAND, 56)
    print("selftest ok")


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        selftest()
    else:
        SKIN.mkdir(parents=True, exist_ok=True)
        LABEL.parent.mkdir(parents=True, exist_ok=True)
        for name, make in IMAGES.items():
            make().save(SKIN / f"{name}.png")
        start_label().save(LABEL)
        print(f"wrote {len(IMAGES)} skin images to {SKIN} and {LABEL.name}")
```

- [ ] **Paso 2: correr `--selftest`** → `selftest ok`. Si falla un píxel, corregir la geometría, no la prueba.
- [ ] **Paso 3: generar y mirar.** `python tools/make_menu_art.py`, luego abrir `main.png`, `title.png` y el rótulo con
  Read (imagen) y revisar: codo con radio interior visible, bloques con código abajo a la derecha, texto legible.
- [ ] **Paso 4: commit** `feat: draw the lcars start menu art and the start button label`.

### Tarea 2: la skin `LCARS.skin7`

**Archivos:** crear `openshell/skin/skin.txt`, `openshell/skin/skin.rc`, `openshell/build-skin.ps1`; produce
`openshell/LCARS.skin7` (versionado: quien no tenga gcc lo usa tal cual).

**Interfaces:** consume los PNG de la Tarea 1 (IDs 1–9 de `skin.rc`); produce `build-skin.ps1 [-Deploy]` (sale con 1
si no compila o si el DLL no expone `SKIN` 1 e `IMAGE` 1–9; `-Deploy` copia sobre la skin instalada).

- [ ] **Paso 1: descriptor y recursos.**

Archivo: `openshell/skin/skin.txt`
```ini
; LCARS skin for the Open-Shell Windows 7 style (lcars-desktop). Original art: tools/make_menu_art.py.
; Build: openshell/build-skin.ps1. Image IDs: openshell/skin/skin.rc. Slices must match tools/make_menu_art.py.
About=LCARS menu for lcars-desktop (github.com/RicketyMajor/lcars-desktop). Original art, MIT license.
Version=3

Main_bitmap=1
Main_bitmap_slices_X=174,1,4,4,1,24
Main_bitmap_slices_Y=84,1,196
Main_bitmap_search=2
Main_bitmap_search_slices_X=174,1,24
Main_bitmap_search_slices_Y=84,1,196
Main_bitmap_jump=1
Main_bitmap_jump_slices_X=174,1,4,4,1,24
Main_bitmap_jump_slices_Y=84,1,196
Main_opacity=alpha
Main2_opacity=alpha
Main_background=#000000

Main_emblem1=9
Main_emblem1_alignH=right
Main_emblem1_alignV=top
Main_emblem1_padding=0,0,24,0

Main_large_icons=0
Main_font="Antonio SemiBold",normal,-16
Main_text_color=#FF9900,#000000,#7F4C00,#000000
Main_padding=182,56,8,8
Main_search_padding=182,56,8,8
Main_jump_padding=182,56,8,8
Main_text_padding=4,5,8,5
Main_icon_padding=6,4,2,4
Main_selection=3
Main_selection_slices_X=12,1,12
Main_selection_slices_Y=12,1,12
Main_split_selection=4
Main_split_selection_slices_X=12,1,4,4,1,12
Main_split_selection_slices_Y=12,1,12
Main_new_selection=#4D3300
Main_arrow_color=#FF9900,#000000
Main_separator=7
Main_separator_slices_X=4,1,4

Main2_font="Antonio SemiBold",normal,-16
Main2_text_color=#9999FF,#000000,#4C4C80,#000000
Main2_padding=8,56,8,8
Main2_text_padding=8,6,8,6
Main2_selection=5
Main2_selection_slices_X=12,1,12
Main2_selection_slices_Y=12,1,12
Main2_split_selection=6
Main2_split_selection_slices_X=12,1,4,4,1,12
Main2_split_selection_slices_Y=12,1,12
Main2_arrow_color=#9999FF,#000000
Main2_separator=7
Main2_separator_slices_X=4,1,4

Shutdown_selection=8
Shutdown_selection_slices_X=12,1,4,4,1,12
Shutdown_selection_slices_Y=12,1,12
Shutdown_search_selection=8
Shutdown_search_selection_slices_X=12,1,4,4,1,12
Shutdown_search_selection_slices_Y=12,1,12
Shutdown_jump_selection=8
Shutdown_jump_selection_slices_X=12,1,4,4,1,12
Shutdown_jump_selection_slices_Y=12,1,12
Shutdown_text_color=#CC6666,#000000
Shutdown_search_text_color=#CC6666,#000000
Shutdown_jump_text_color=#CC6666,#000000
Shutdown_arrow_color=#CC6666,#000000
Shutdown_search_arrow_color=#CC6666,#000000
Shutdown_jump_arrow_color=#CC6666,#000000

Programs_background=#000000
Programs_text_color=#FF9900,#000000,#7F4C00,#000000
Programs_selection=3
Programs_selection_slices_X=12,1,12
Programs_selection_slices_Y=12,1,12
Programs_new_selection=#4D3300

List_selection=3
List_selection_slices_X=12,1,12
List_selection_slices_Y=12,1,12

Submenu_background=#000000
Submenu_font="Antonio SemiBold",normal,-16
Submenu_text_color=#FF9900,#000000,#7F4C00,#000000
Submenu_selection=3
Submenu_selection_slices_X=12,1,12
Submenu_selection_slices_Y=12,1,12
Submenu_arrow_color=#FF9900,#000000

Search_text_color=#FF9900
Search_text_background=#1A1A2E
```

Archivo: `openshell/skin/skin.rc`
```c
1 SKIN "skin.txt"
1 IMAGE "main.png"
2 IMAGE "main3.png"
3 IMAGE "sel1.png"
4 IMAGE "split1.png"
5 IMAGE "sel2.png"
6 IMAGE "split2.png"
7 IMAGE "sep.png"
8 IMAGE "shutdown.png"
9 IMAGE "title.png"
```

- [ ] **Paso 2: el script de compilación con su chequeo.**

Archivo: `openshell/build-skin.ps1`
```powershell
# Builds openshell\LCARS.skin7, the resource-only DLL Open-Shell loads as a skin, from openshell\skin\
# (skin.txt + PNGs from tools\make_menu_art.py) with windres + gcc (Strawberry Perl ships both).
# Usage: powershell -ExecutionPolicy Bypass -File openshell\build-skin.ps1 [-Deploy]
#   -Deploy copies it over the installed skin; tools\install-openshell.ps1 makes that one file writable by you,
#   so no admin is needed. The menu reloads a changed skin the next time it opens.
param([switch]$Deploy)
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'skin'
$out = Join-Path $PSScriptRoot 'LCARS.skin7'
$obj = Join-Path $env:TEMP 'lcars-skin.o'
Push-Location $src   # windres resolves the file names in skin.rc from here
try {
    & windres -i skin.rc -o $obj -O coff; if ($LASTEXITCODE) { throw 'windres failed' }
    & gcc -shared -nostdlib -s '-Wl,--entry=0,--no-insert-timestamp' -o $out $obj  # same input, same bytes; if ($LASTEXITCODE) { throw 'gcc failed' }
}
finally { Pop-Location; Remove-Item $obj -ErrorAction SilentlyContinue }

# Check: load it as data, the way Open-Shell does (SkinManager.cpp:3137), and find every resource.
Add-Type -Namespace Lcars -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)] public static extern IntPtr LoadLibraryEx(string f, IntPtr h, uint flags);
[DllImport("kernel32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindResource(IntPtr m, IntPtr name, string type);
[DllImport("kernel32.dll")] public static extern bool FreeLibrary(IntPtr m);
'@
$h = [Lcars.Res]::LoadLibraryEx($out, [IntPtr]::Zero, 0x22)  # LOAD_LIBRARY_AS_DATAFILE | AS_IMAGE_RESOURCE
if ($h -eq [IntPtr]::Zero) { throw "cannot load $out" }
$missing = @()
if ([Lcars.Res]::FindResource($h, [IntPtr]1, 'SKIN') -eq [IntPtr]::Zero) { $missing += 'SKIN 1' }
foreach ($i in 1..9) { if ([Lcars.Res]::FindResource($h, [IntPtr]$i, 'IMAGE') -eq [IntPtr]::Zero) { $missing += "IMAGE $i" } }
[Lcars.Res]::FreeLibrary($h) | Out-Null
if ($missing) { throw "missing resources: $($missing -join ', ')" }
"built $out ($((Get-Item $out).Length) bytes)"

if ($Deploy) {
    $dst = Join-Path $env:ProgramFiles 'Open-Shell\Skins\LCARS.skin7'
    Copy-Item $out $dst -Force
    "deployed to $dst"
}
```

- [ ] **Paso 3: compilar.** `powershell -ExecutionPolicy Bypass -File openshell\build-skin.ps1` → `built …LCARS.skin7`.
  Probar el fallo: renombrar un PNG un momento → `windres failed`; devolverlo.
- [ ] **Paso 4: anotar la desviación** (arte embebido + archivo escribible) en `decisions/log.md`.
- [ ] **Paso 5: commit** `feat: add the lcars open-shell skin and its build script`.

### Tarea 3: botón Inicio y Aero Peek en Windhawk

**Archivos:** modificar `windhawk/taskbar-styler.json` y `windhawk/install-mods.ps1`; `windhawk/mods.md` (tabla).

**Interfaces:** consume `windhawk/assets/start-01-access-v1.png` (Tarea 1); produce el arreglo `$mods` con 3 mods.

- [ ] **Paso 1: reglas del botón.** Con Python (no `sed`: rutas con `\`), sobre el JSON:
  quitar del arreglo `controlStyles` la regla cuyo target termina en `> Border#BackgroundElement` y empieza por
  `Taskbar.ExperienceToggleButton#LaunchListButton` (la del `Background@PointerOver` que nunca se aplicó); dejar la de
  `Width=150`; poner `styleConstants` = `["startLabel=C:\\Users\\Usuario\\Documents\\dev\\star-trek-interface\\windhawk\\assets\\start-01-access-v1.png"]`;
  y **agregar al final** las tres reglas de `../sources/investigacion-boton-inicio.md` §2.2 (panel con
  `Background:=<ImageBrush Stretch="None" ImageSource="$startLabel" />`; `AnimatedVisualPlayer#Icon` con y sin `Grid`
  → `Visibility=Collapsed`; `BackgroundElement` con y sin `Grid` → `Background:=Transparent`, `BorderBrush:=Transparent`,
  `CornerRadius=0`). Gana la última regla (`styler:17095`): por eso al final.
- [ ] **Paso 2: `install-mods.ps1`.** Justo después de `$styler = Get-Content … | ConvertFrom-Json`, reescribir la
  constante con la ruta real del repo (el JSON se puede pegar a mano en la UI; el script no depende de dónde esté el repo):

```powershell
# The Start label path in the JSON is this machine's; point it at wherever the repo lives.
$label = Join-Path $PSScriptRoot 'assets\start-01-access-v1.png'
$styler.styleConstants = @($styler.styleConstants | ForEach-Object { if ($_ -like 'startLabel=*') { "startLabel=$label" } else { $_ } })
```

  y agregar al arreglo `$mods` el bloque de la auditoría:

```powershell
    @{ Id = 'taskbar-show-desktop-button-aero-peek'; Version = '1.0.2'; Include = 'explorer.exe'
       Dll = 'e8a30ab97bc1d452f58fd005d1a9fa3c7970abae602bb7293307d75840b28431'
       Src = 'db617ef468ab6aa85c655dc9892af9bfcf10fd9e52ef9383b58fcb4f12d0c30e'
       Settings = [ordered]@{ hoverDelay = 500 } }
```
- [ ] **Paso 3: verificar sin tocar nada.** `powershell -ExecutionPolicy Bypass -File windhawk\install-mods.ps1 -Check`
  → aparecen `styleConstants[0] = startLabel=C:\…\windhawk\assets\start-01-access-v1.png`, las tres reglas nuevas al
  final y `== taskbar-show-desktop-button-aero-peek 1.0.2` con `hoverDelay = 500`.
- [ ] **Paso 4:** fila de Aero Peek en `windhawk/mods.md`. **Commit** `feat: label the start button and add aero peek`.

### Tarea 4: instalador elevado (un UAC)

**Archivos:** crear `tools/install-openshell.ps1`.

**Interfaces:** `install-openshell.ps1 [-Check | -Remove]`. `-Check` (sin admin) sale con 0 si: `StartMenu.exe` existe,
`Update=0` en HKLM, la skin instalada tiene el mismo sha256 que `openshell/LCARS.skin7`, el pin de winget existe y
`StartMenu` corre. Registro en `backup/install-openshell.log`.

- [ ] **Paso 1: escribir el script.**

Archivo: `tools/install-openshell.ps1`
```powershell
# Open-Shell 4.4.198 (Start menu only) + the LCARS skin + the Windhawk mods, in ONE elevated run.
# Audit: context/sources/auditoria-openshell.md (verdict: conditional; this script applies its conditions).
# Usage (one UAC prompt):
#   Start-Process powershell -Verb RunAs -Wait -ArgumentList '-ExecutionPolicy Bypass -File <repo>\tools\install-openshell.ps1'
#   powershell -File tools\install-openshell.ps1 -Check    verify, no admin (exit 1 on a problem)
#   elevated:  ... install-openshell.ps1 -Remove            unpin and uninstall Open-Shell
# Then run install.ps1 (no admin): it imports openshell\settings.xml and starts the menu.
param([switch]$Check, [switch]$Remove)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$id = 'Open-Shell.Open-Shell-Menu'
$version = '4.4.198'
$dir = Join-Path $env:ProgramFiles 'Open-Shell'
$skin = Join-Path $repo 'openshell\LCARS.skin7'
$skinDst = Join-Path $dir 'Skins\LCARS.skin7'

if ($Check) {
    $exe = Test-Path (Join-Path $dir 'StartMenu.exe'); 'installed: ' + $exe
    $upd = (Get-ItemProperty 'HKLM:\SOFTWARE\OpenShell\OpenShell' -Name Update -ErrorAction SilentlyContinue).Update
    'update check off (HKLM Update=0): ' + ($upd -eq 0)
    $same = (Test-Path $skinDst) -and (Get-FileHash $skinDst).Hash -eq (Get-FileHash $skin).Hash; 'skin current: ' + $same
    $pin = [bool](winget pin list --id $id --exact 2>$null | Select-String -SimpleMatch $id); 'winget pin: ' + $pin
    $run = [bool](Get-Process StartMenu -ErrorAction SilentlyContinue); 'running: ' + $run
    if ($exe -and $upd -eq 0 -and $same -and $pin -and $run) { exit 0 } else { exit 1 }
}

$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators')
if (-not $admin) { throw 'Run this elevated (see the usage at the top).' }
New-Item -ItemType Directory -Force (Join-Path $repo 'backup') | Out-Null
Start-Transcript (Join-Path $repo 'backup\install-openshell.log') -Append | Out-Null
try {
    if ($Remove) {
        winget pin remove --id $id --exact
        winget uninstall --id $id --exact --silent
        return
    }
    if (-not (Test-Path (Join-Path $dir 'StartMenu.exe'))) {
        # NOSTART=1: the setup would start StartMenu.exe elevated; install.ps1 starts it as the user instead.
        winget install --id $id --exact --version $version --source winget --scope machine `
            --custom 'ADDLOCAL=StartMenu NOSTART=1' --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE) { throw "winget install failed ($LASTEXITCODE)" }
    }
    # Audit condition 1: no weekly version check (HKLM wins over HKCU and locks the setting).
    reg add 'HKLM\SOFTWARE\OpenShell\OpenShell' /v Update /t REG_DWORD /d 0 /f /reg:64 | Out-Null
    # Audit condition 4: pin the version.
    if (-not (winget pin list --id $id --exact 2>$null | Select-String -SimpleMatch $id)) { winget pin add --id $id --exact --blocking }
    # The skin: Open-Shell only reads Program Files\Open-Shell\Skins. This one file is made writable by the
    # installing user so openshell\build-skin.ps1 -Deploy can update it without admin (it is loaded as data only).
    Copy-Item $skin $skinDst -Force
    $me = [Security.Principal.WindowsIdentity]::GetCurrent().Name
    icacls $skinDst /grant "${me}:(M)" | Out-Null
    # Label of the Windows 7 shutdown button (the text comes from the translations, MenuContainer.cpp:1389).
    # settings.xml sets Language=en-US, so the [en-US] section is the one read (StartMenuL10N.ini:976 at v4.4.198).
    $l10n = Join-Path $dir 'StartMenuL10N.ini'
    if (-not (Test-Path "$l10n.bak")) { Copy-Item $l10n "$l10n.bak" }
    $lines = [IO.File]::ReadAllLines($l10n)   # UTF-8 with BOM
    $inUs = $false
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].StartsWith('[')) { $inUs = $lines[$i].StartsWith('[en-US]') }
        elseif ($inUs -and $lines[$i] -match '^Menu\.Shutdown\s*=') { $lines[$i] = 'Menu.Shutdown = POWER DOWN' }
    }
    [IO.File]::WriteAllLines($l10n, $lines, (New-Object Text.UTF8Encoding $true))
    # The Windhawk mods (Start label, Aero Peek) need admin too: same prompt.
    & (Join-Path $repo 'windhawk\install-mods.ps1')
    'open-shell: done'
}
finally { Stop-Transcript | Out-Null }
```

- [ ] **Paso 2: revisión adversaria antes del UAC** (`doubt-driven-development`, agente Opus con contexto limpio):
  darle el script, la auditoría de Open-Shell y las trampas T120/T155; pedir fallas que dejen el PC peor (Explorer
  detenido por #2070, winget que pide confirmación, `icacls` con nombre equivocado, `install-mods.ps1` que falla a medias).
  Corregir lo que encuentre.
- [ ] **Paso 3: el UAC.** Comprobar que Alonso no juega (`Get-Process` de League) y **avisarle**; correr
  `Start-Process powershell -Verb RunAs -Wait -ArgumentList '-ExecutionPolicy Bypass -File C:\Users\Usuario\Documents\dev\star-trek-interface\tools\install-openshell.ps1'`.
  Después: `Get-Process explorer` (si no está, `Invoke-CimMethod Win32_Process Create explorer.exe`, condición 5),
  leer `backup/install-openshell.log`.
- [ ] **Paso 4: el rótulo POWER DOWN.** Leer `C:\Program Files\Open-Shell\StartMenuL10N.ini` (formato y sección del
  idioma que usa el menú; `Language` se fija en `en-US` en la Tarea 5). Si una línea `Menu.Shutdown=POWER DOWN` en
  esa sección basta, completar el bloque del Paso 1 (idempotente: no duplicar la línea; copia `StartMenuL10N.ini.bak`
  la primera vez) y aplicarlo con el mismo comando elevado **solo si** se puede juntar con otro paso que necesite UAC;
  si no, dejarlo para el próximo arranque elevado y anotar la desviación.
- [ ] **Paso 5: commit** `feat: install open-shell, the skin and the windhawk mods in one elevated run`.

### Tarea 5: ajustes del menú y parte sin administrador

**Archivos:** crear `openshell/settings.xml`; modificar `install.ps1` (sección 6 nueva).

**Interfaces:** consume `StartMenu.exe -backup/-xml` (`StartMenu.cpp:568-594`); produce el menú corriendo como el
usuario y `install.ps1` idempotente.

- [ ] **Paso 1: formato real.** Con Open-Shell instalado (sin arrancar):
  `& "C:\Program Files\Open-Shell\StartMenu.exe" -backup "$env:TEMP\os-default.xml"` y leerlo (cómo escribe radios,
  booleanos y multilínea, p. ej. `MenuItems7`).
- [ ] **Paso 2: escribir `openshell/settings.xml` completo** (`-xml` resetea lo que falte), con este contenido de
  ajustes (formato del Paso 1): `MenuStyle=Win7`; `SkinW7=LCARS`; `SkinOptionsW7` vacío; `MouseClick` y `WinKey` =
  `ClassicMenu`; `ShiftClick` y `ShiftWin` = `WindowsMenu`; `EnableStartButton=0`; `CustomTaskbar=0`;
  `Language=en-US`; `ProgramsStyle=Inline`; `PinnedPrograms=PinnedItems` (fijados) y `RecentPrograms=Frequent`
  (más usados); `MainMenuAnimation=None`; `MenuShadow=0`; `SearchHint=1`; `SearchHintText=ENTER QUERY`;
  `SearchInternet=0`; `ShutdownCommand=CommandShutdown`; `SoundMain`/`SoundPopup`/`SoundCommand` = rutas a
  `click.wav`, `hover.wav`, `confirm.wav` del repo; `ReportSkinErrors=1` (mientras se prueba; 0 al cerrar);
  `AutoStart=1`; y `MenuItems7` con estas entradas (comandos de `g_DefaultStartMenu781`, `SettingsUI.cpp:1371`):

```
Item1.Command=user_files        Item1.Label=CREW QUARTERS 10    Item1.Settings=NOEXPAND
Item2.Command=user_documents    Item2.Label=PERSONAL LOGS 11    Item2.Settings=NOEXPAND
Item3.Command=downloads         Item3.Label=INCOMING DATA 12    Item3.Settings=NOEXPAND
Item4.Command=user_pictures     Item4.Label=VISUAL RECORDS 13   Item4.Settings=NOEXPAND
Item5.Command=user_music        Item5.Label=AUDIO ARCHIVE 14    Item5.Settings=NOEXPAND
Item6.Command=user_videos       Item6.Label=HOLO RECORDS 15     Item6.Settings=NOEXPAND
Item7.Command=separator
Item8.Command=computer          Item8.Label=MAIN COMPUTER 20    Item8.Settings=NOEXPAND
Item9.Command=separator
Item10.Command=pc_settings      Item10.Label=ENGINEERING 30     Item10.Settings=TRACK_RECENT
Item11.Command=control_panel    Item11.Label=SYSTEMS CONTROL 31 Item11.Settings=TRACK_RECENT
Item12.Command=separator
Item13.Command=recent_documents Item13.Label=RECENT ENTRIES 40
Item14.Command=run              Item14.Label=DIRECT COMMAND 41
```
  (una línea `ItemN.Clave=valor` por fila en el XML; el formato de columnas de arriba es solo para leerlo).

- [ ] **Paso 3: sección 6 de `install.ps1`** (después de la 5, sin admin):

```powershell
# 6. Start menu (Open-Shell, installed elevated by tools\install-openshell.ps1): settings, classic context menu,
#    Aero Peek, and the menu process started as this user, outside this terminal's process tree.
$sm = Join-Path $env:ProgramFiles 'Open-Shell\StartMenu.exe'
if (-not (Test-Path $sm)) { 'start menu: Open-Shell not installed (run tools\install-openshell.ps1 elevated)' }
else {
    & $sm -xml (Join-Path $repo 'openshell\settings.xml') | Out-Null
    $restart = Set-Value 'HKCU:\Software\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32' '(default)' ''
    $restart = (Set-Value 'HKCU:\Software\Microsoft\Windows\DWM' 'EnableAeroPeek' 1 'DWord') -or $restart
    if ($restart) { Stop-Process -Name explorer -Force; Start-Sleep 3; 'explorer: restarted (classic context menu, Peek)' }
    if (-not (Get-Process StartMenu -ErrorAction SilentlyContinue)) {
        Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$sm`" -autorun" } | Out-Null
    }
    'start menu: settings imported, running'
}
```
  Ajustar `-autorun` si al leer `StartMenu.cpp` (tag v4.4.198) el arranque sin argumentos es el correcto. Si Windows
  no relanza `explorer` solo en 5 s, lanzarlo con `Win32_Process.Create`.
- [ ] **Paso 4: correr** `powershell -ExecutionPolicy Bypass -File install.ps1` (escritorio libre) → la línea
  `start menu: settings imported, running`; `install-openshell.ps1 -Check` → 0.
- [ ] **Paso 5: commit** `feat: add the open-shell settings and start the menu from install.ps1`.

### Tarea 6: prueba automática, crítica visual y presupuesto

**Archivos:** crear `tools/test-menu.ps1`; modificar `tools/medir.ps1` (`'StartMenu'` en `$names`).

**Interfaces:** `test-menu.ps1` sale con 0 si pasan las cinco pruebas; deja `$env:TEMP\lcars-menu.png`.

- [ ] **Paso 1: escribir la prueba.** Clase de la ventana del menú: confirmarla en el código (`MenuContainer.cpp`,
  `RegisterClass`/`WNDCLASS` de `CMenuContainer`) antes de escribirla en el script. Pruebas: (1) tecla Win
  (`keybd_event` VK_LWIN) → ventana del menú visible en ≤ 1 s → Escape; (2) clic en (75, 1052) → menú → Escape;
  (3) clic en (145, 1052) → menú → Escape; (4) Shift+Win → la ventana `Windows.UI.Core.CoreWindow` de
  `StartMenuExperienceHost` deja de estar *cloaked* (`DwmGetWindowAttribute` 14) → Escape; (5) Win, escribir
  `notepad`, Enter → aparece un proceso Notepad nuevo → cerrarlo con `WM_CLOSE`. Con el menú abierto en (1), captura
  con `tools/captura.ps1 -Out $env:TEMP\lcars-menu.png`. Mouse con `SetCursorPos` + `mouse_event`, como
  `tools/test-launchers.ps1` (reusar su bloque `Add-Type`).
- [ ] **Paso 2: correr** (escritorio libre). Si una prueba falla: `systematic-debugging`, no tocar la prueba.
- [ ] **Paso 3: crítica visual.** Abrir la captura; `impeccable` (critique) contra el marco: alineación de la banda
  con la columna (x 0–150), codo, legibilidad de Antonio, píldoras, título, POWER DOWN, búsqueda. Ajustar
  `skin.txt`/arte y `build-skin.ps1 -Deploy` (sin UAC) hasta que no queden arreglos materiales.
- [ ] **Paso 4: Aero Peek y clic derecho.** Mouse a la esquina inferior derecha (botón «Mostrar escritorio»), 1 s,
  captura: las ventanas se ven transparentes. Clic derecho en el escritorio vacío: menú clásico (captura). Escape.
- [ ] **Paso 5: presupuesto.** `'StartMenu'` en `$names` de `medir.ps1`; `medir.ps1 -Seconds 60` → `LAYER` ≤ 40 MB
  privados y < 1 % de CPU. `ReportSkinErrors=0` en `settings.xml` y reimportar.
- [ ] **Paso 6: commit** `test: add an end-to-end check for the start menu`.

### Tarea 7: documentación y cierre (`verify-and-stop`)

**Archivos:** `README.md` (Install, Customize, Uninstall), `windhawk/mods.md`, la spec (estado del sub-proyecto 2),
`decisions/log.md`, el handoff 003, `context/README.md`.

- [ ] **Paso 1: README.** Install: paso «Start menu» (`install-openshell.ps1` elevado y luego `install.ps1`).
  Customize: arte y rótulos (`make_menu_art.py`, `skin.txt`, `build-skin.ps1 -Deploy`, `settings.xml`). Uninstall:
  `install-openshell.ps1 -Remove`, borrar la clave del menú contextual y reiniciar el Explorador.
- [ ] **Paso 2: verificación final** contra los criterios de la spec (sección 2): `test-menu.ps1` → 0;
  `install-openshell.ps1 -Check` → 0; `install-mods.ps1 -Check`; capturas de menú, Peek y clic derecho;
  `medir.ps1`. Cada criterio con su evidencia o su desviación anotada.
- [ ] **Paso 3:** spec y decisiones al día; commit `docs: close phase 2 start menu sub-project`; push a la cola.
