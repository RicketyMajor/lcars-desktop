# Plan: fase 2, sub-proyecto 1 (audio)

> **Para quien ejecute:** tareas en orden, con casillas `- [ ]`. Spec: `2026-12-06-fase2-design.md` (sección 1).
> Auditoría: `../sources/auditoria-soundkeeper.md`.
> **Cerrado (sesión 003, 2026-12-06):** los dos JBL oyen hover y click tras 2 min de silencio con el modo por defecto
> (`sleepy`, Fluctuate); no hizo falta subir de escalón. Sonidos v3 adoptados. **Avance anterior (2026-12-06):** Tareas 1 y 3 hechas; Tarea 2: ecualización revisada (apagada) y **JBL Go 3 ok con el modo
> por defecto** (`sleepy`, Fluctuate), falta repetir los pasos 2–5 con los audífonos Tune 770NC; Tarea 4: README hecho. Propuestas de sonido: `../sources/sonidos-star-trek.md` (sección 4).

**Meta:** que el primer sonido corto tras un rato de silencio se oiga por Bluetooth (Sound Keeper) y dejar una vista
previa de sonidos v3 para que Alonso elija, sin tocar los actuales.

**Arquitectura:** `tools/install-soundkeeper.ps1` instala, verifica (`-Check`) y desinstala (`-Remove`) Sound Keeper
1.3.6 portable, por usuario, sin UAC, con autoarranque por acceso directo. `tools/make_sounds.py` gana un diccionario
`PREVIEW` (v3) y la opción `--preview DIR`, que escribe `<nombre>-v3.wav` junto a una copia `<nombre>-v2.wav`.

**Herramientas:** PowerShell 5.1, Python 3.12 (solo stdlib), `tar` de Windows (lee `.7z`).

## Restricciones globales (de la spec)
- Toda la capa ≤ 40 MB de memoria privada y < 1 % de CPU (`tools/medir.ps1`).
- Terceros auditados y fijados: Sound Keeper **1.3.6**, `.7z` sha256 `50373FFD393E3EDC7658528392AF51F63D9B83108C8F8C6A462BE4DD8280CD7B`,
  exe sha256 `51D0E490EFDB009A08D3CC2EB40869CE138E01F76ADA866BDF0D8B45FEE806EC`, firma `CN=Evgenij Vrublevskij`.
  **No** usar `winget install SoundKeeper` (es otro proyecto).
- Modo `Primary` (por defecto), con `sleepy`; ruta y argumentos entre comillas (el exe busca ajustes con `strstr`).
- Procesos que deben sobrevivir a la sesión de Claude se lanzan con `Win32_Process.Create` (T120).
- Código y README en inglés; `context/` en español. Commits sin firma de Claude; push solo a `queue main:lcars`.
- Los `.wav` actuales no cambian en este sub-proyecto.

---

### Tarea 1: instalador de Sound Keeper

**Archivos:** crear `tools/install-soundkeeper.ps1`; modificar `tools/medir.ps1:9` (lista `$names`).

**Interfaces:** produce `install-soundkeeper.ps1 [-Mode <args>] | -Check | -Remove`; `-Check` sale con 0 si todo
está bien y 1 si no.

- [x] **Paso 1: escribir el script**

```powershell
# Sound Keeper 1.3.6 (audit: context/sources/auditoria-soundkeeper.md) keeps the default audio output awake, so
# Bluetooth devices do not swallow the start of short sounds. Per user, no admin rights, idempotent.
# Usage: powershell -File tools\install-soundkeeper.ps1 [-Mode "sleepy"]   install or switch mode
#        powershell -File tools\install-soundkeeper.ps1 -Check             verify (exit 1 on a problem)
#        powershell -File tools\install-soundkeeper.ps1 -Remove            stop and delete
param([string]$Mode = 'sleepy', [switch]$Check, [switch]$Remove)
$ErrorActionPreference = 'Stop'
$dir = "$env:USERPROFILE\.cache\finalistas\soundkeeper"
$exe = Join-Path $dir 'SoundKeeper64.exe'
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Sound Keeper.lnk'
$url = 'https://veg.by/files/winsoft/soundkeeper_v1.3.6.7z'
$sha7z = '50373FFD393E3EDC7658528392AF51F63D9B83108C8F8C6A462BE4DD8280CD7B'
$shaExe = '51D0E490EFDB009A08D3CC2EB40869CE138E01F76ADA866BDF0D8B45FEE806EC'

function Test-Exe {
    if (-not (Test-Path $exe)) { return $false }
    if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne $shaExe) { return $false }
    $sig = Get-AuthenticodeSignature $exe
    $sig.Status -eq 'Valid' -and $sig.SignerCertificate.Subject -like 'CN=Evgenij Vrublevskij,*'
}
function Get-Running { Get-CimInstance Win32_Process -Filter "Name='SoundKeeper64.exe'" }

if ($Remove) {
    if (Test-Path $exe) { & $exe kill; Start-Sleep 1 }
    Remove-Item $lnk, $dir -Recurse -Force -ErrorAction SilentlyContinue
    'removed'; exit 0
}

if ($Check) {
    $ok = Test-Exe; 'exe hash+signature: ' + $ok
    $sc = if (Test-Path $lnk) { (New-Object -ComObject WScript.Shell).CreateShortcut($lnk) }
    $okLnk = $sc -and $sc.TargetPath -eq $exe; 'startup shortcut: ' + $okLnk + $(if ($sc) { " [$($sc.Arguments)]" })
    $run = Get-Running; 'running: ' + [bool]$run + $(if ($run) { " [$($run.CommandLine)]" })
    'audio engine (audiodg) up: ' + [bool](Get-Process audiodg -ErrorAction SilentlyContinue)
    if ($ok -and $okLnk -and $run) { exit 0 } else { exit 1 }
}

if (-not (Test-Exe)) {
    New-Item -ItemType Directory -Force $dir | Out-Null
    $arc = Join-Path $dir 'soundkeeper_v1.3.6.7z'
    Invoke-WebRequest -Uri $url -OutFile $arc -UseBasicParsing
    if ((Get-FileHash $arc -Algorithm SHA256).Hash -ne $sha7z) { Remove-Item $arc; throw 'archive sha256 mismatch' }
    tar -xf $arc -C $dir SoundKeeper64.exe ReadMe.txt
    Remove-Item $arc
    if (-not (Test-Exe)) { Remove-Item $exe -ErrorAction SilentlyContinue; throw 'exe hash or signature mismatch' }
}
# Startup shortcut: quoted target, mode as arguments.
$sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$sc.TargetPath = $exe; $sc.Arguments = $Mode; $sc.WorkingDirectory = $dir; $sc.Save()
# A new instance replaces the running one; started outside this shell's process tree.
Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$exe`" $Mode" } | Out-Null
Start-Sleep 2
"installed, mode: $Mode"
```

- [x] **Paso 2: comprobar que `-Check` falla antes de instalar**

Correr: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-soundkeeper.ps1 -Check; echo $?`
Esperado: `exe hash+signature: False` … y código de salida 1.

- [x] **Paso 3: instalar y verificar**

Correr: `powershell -NoProfile -ExecutionPolicy Bypass -File tools/install-soundkeeper.ps1` y luego `-Check`.
Esperado: `installed, mode: sleepy`; luego las cuatro líneas en `True` (audiodg incluido) y salida 0.

- [x] **Paso 4: leer el `ReadMe.txt` instalado y confirmar la sintaxis de modos**

Correr: `Select-String -Path "$env:USERPROFILE\.cache\finalistas\soundkeeper\ReadMe.txt" -Pattern 'sine|pink|sleepy|fluctuate' -Context 0,2`
Esperado: confirmar cómo se escriben `sine` con frecuencia y amplitud, `pink` con amplitud y si `sleepy` se combina
con ellos. Anotar la forma exacta en la Tarea 2 antes de usarla.

- [x] **Paso 5: sumar Sound Keeper al presupuesto y medir**

En `tools/medir.ps1`, agregar `'SoundKeeper64'` al principio de la lista `$names`. Correr `tools/medir.ps1 -Seconds 60`.
Esperado: aparece `SoundKeeper64` (≈ 1–2 MB privados) y la línea `LAYER` sigue ≤ 40 MB privados y < 1 % de CPU.

- [x] **Paso 6: commit**

```bash
git add tools/install-soundkeeper.ps1 tools/medir.ps1
git commit -m "feat: add a pinned sound keeper install to keep bluetooth audio awake"
```

### Tarea 2: escalera de modos con los dos JBL (con Alonso)

**Archivos:** ninguno nuevo; el modo elegido queda en el acceso directo (lo escribe la Tarea 1).

- [x] **Paso 1: ecualización de sonoridad.** Leer en el registro si la salida predeterminada la tiene encendida:
  `Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\Render' | ForEach-Object { $f = Get-ItemProperty "$($_.PSPath)\FxProperties" -ErrorAction SilentlyContinue; $n = (Get-ItemProperty "$($_.PSPath)\Properties" -ErrorAction SilentlyContinue).'{a45c254e-df1c-4efd-8020-67d146a850e0},14'; if ($n -match 'JBL') { "$n LE=" + $f.'{fc52a749-4be9-4510-896e-966ba6525980},3' } }`.
  Si alguna sale encendida (valor distinto de vacío o 0), pedir a Alonso que la apague en `mmsys.cpl` → dispositivo
  → Mejoras (requiere su clic; condición 6 de la auditoría).
- [x] **Paso 2: prueba en frío con los audífonos** (con el escritorio libre; ver `pausar-ui-si-juega`): no reproducir
  nada durante 2 min; luego `(New-Object Media.SoundPlayer "$PWD\rainmeter\LCARS\@Resources\Sounds\hover.wav").PlaySync()`
  y, 3 s después, `click.wav`. Preguntar a Alonso, en una sola pregunta, si oyó los dos.
- [x] **Paso 3: si no se oyeron**, pasar al siguiente escalón (sintaxis de la auditoría; si el `ReadMe.txt` de la
  Tarea 1, paso 4, la escribe distinto, usar la del `ReadMe.txt`):
  `tools/install-soundkeeper.ps1 -Mode "sine -f 5 -a 1 sleepy"` y repetir el paso 2; si sigue sin oírse,
  `-Mode "pink -a 0.1 sleepy"`. En un modo audible, preguntar además si se oye un siseo o un tono con la sala en silencio.
- Nota: la propuesta 5 de `sonidos-star-trek.md` (sonidos de evento largos para Bluetooth) no entra: era opcional
  «solo si Sound Keeper no se adopta o no funciona». Si la escalera falla en un JBL, se retoma.
- [x] **Paso 4: repetir los pasos 2 y 3 con el parlante JBL Go 3** como salida predeterminada (Alonso lo cambia). Si
  cada dispositivo pide un modo distinto, quedarse con el más bajo que sirva para los dos.
- [x] **Paso 5: dejar el modo final** con `tools/install-soundkeeper.ps1 -Mode "<modo final>"` y `-Check` en 0.

### Tarea 3: vista previa de sonidos v3

**Archivos:** modificar `tools/make_sounds.py`; modificar `.gitignore` (agregar `preview/`).

**Interfaces:** produce `note(f, ms, f1=None, timbre="pair", attack_ms=5, tau_s=0.06)`, `mix(*events)` con eventos
`(start_ms, samples)`, `PREVIEW: dict[str, callable]`, y `python tools/make_sounds.py --preview DIR`.

- [x] **Paso 1: escribir la prueba que falla.** En `selftest()`, después del bucle actual, agregar:

```python
    for name, make in PREVIEW.items():
        s = normalize(make(), name)
        ms = len(s) * 1000 / RATE
        assert 20 <= ms <= 1500, (name, ms)
        assert all(math.isfinite(x) for x in s), name
        assert max(abs(x) for x in s) <= PEAK + 1e-9, name
        assert abs(s[-1]) < 0.01 * PEAK, (name, "ends with a click")
    assert set(SOUNDS) <= set(PREVIEW), "every current sound needs a v3 version"
```

- [x] **Paso 2: correr y ver que falla.** `python tools/make_sounds.py --selftest` → `NameError: name 'PREVIEW' is not defined`.

- [x] **Paso 3: implementar** (después de `SOUNDS` y antes de `LEVEL`):

```python
# v3 preview (context/sources/sonidos-star-trek.md, section 4): fixed pitch, LCARS "pair" timbre (a partial at
# 11/12), fifths on the C# pentatonic, notes that ring out instead of being cut (no click at the end).
def note(f, ms, f1=None, timbre="pair", attack_ms=5, tau_s=0.06):
    """One v3 note: pitch f (gliding to f1 within ms if given), then a free tail to about -60 dB."""
    f1 = f1 or f
    gate = int(RATE * ms / 1000)
    n = gate + int(RATE * 7 * tau_s)
    attack = max(1, int(RATE * attack_ms / 1000))
    out, phase = [], 0.0
    for i in range(n):
        phase += 2 * math.pi * f * (f1 / f) ** (min(i, gate) / gate) / RATE
        env = min(1.0, i / attack) * math.exp(-i / RATE / tau_s)
        body = math.sin(phase) + (0.55 * math.sin(phase * 11 / 12) if timbre == "pair" else 0.2 * math.sin(2 * phase))
        out.append(env * body)
    return out


def mix(*events):
    """events: (start_ms, samples); overlapping tails add up."""
    starts = [int(RATE * t / 1000) for t, _ in events]
    out = [0.0] * max(st + len(s) for st, (_, s) in zip(starts, events))
    for st, (_, s) in zip(starts, events):
        for i, v in enumerate(s):
            out[st + i] += v
    return out


def working(seconds=1.0, seed=1701):
    """'Processing' chatter: pairs of 14 ms blips 30 ms apart, one pair every 100 ms, pentatonic C#7-A#7."""
    rng = random.Random(seed)
    events = []
    for k in range(int(seconds * 10)):
        f = rng.choice([2217, 2489, 2960, 3322, 3729])
        blip = note(f, 14, timbre="key", attack_ms=3, tau_s=0.007)
        events += [(k * 100, blip), (k * 100 + 30, blip)]
    return mix(*events)


PREVIEW = {
    "click": lambda: note(1865, 60, timbre="key", attack_ms=4, tau_s=0.03),
    "hover": lambda: note(2217, 15, timbre="key", attack_ms=3, tau_s=0.012),
    "confirm": lambda: mix((0, note(1109, 60)), (125, note(1661, 90))),
    "deny": lambda: mix((0, note(830, 90, 622)), (125, note(622, 120, 466))),
    "alert": lambda: mix((0, note(622, 180, tau_s=0.12)), (220, note(622, 180, tau_s=0.12))),
    "boot": lambda: mix(*[(i * 62.5, note(f, 50)) for i, f in enumerate([1109, 1245, 1480, 1661])],
                        (250, note(2217, 170, tau_s=0.1))),
    "notify": lambda: mix((0, note(1661, 60)), (125, note(2489, 100))),
    "usb-in": lambda: mix((0, note(1480, 60)), (62.5, note(2217, 90))),
    "usb-out": lambda: mix((0, note(2217, 60)), (62.5, note(1480, 90))),
    "working": working,
}
```

Agregar `import random` y `import shutil` arriba, y `"working": 0.3` al diccionario `LEVEL`.

- [x] **Paso 4: la opción `--preview`.** En el bloque `__main__`, antes del `else`:

```python
    elif "--preview" in sys.argv:
        dest = Path(sys.argv[sys.argv.index("--preview") + 1])
        dest.mkdir(parents=True, exist_ok=True)
        for name, make in PREVIEW.items():
            write(dest / f"{name}-v3.wav", normalize(make(), name))
            if (OUT / f"{name}.wav").exists():
                shutil.copy(OUT / f"{name}.wav", dest / f"{name}-v2.wav")
        print(f"wrote {len(PREVIEW)} v3 sounds (and the current v2 ones) to {dest}")
```

Y en el docstring del módulo: `python tools/make_sounds.py --preview preview/sounds-v3  # v3 next to v2, for listening`.

- [x] **Paso 5: correr la prueba y generar.** `python tools/make_sounds.py --selftest` → `selftest ok`. Luego
  `python tools/make_sounds.py --preview preview/sounds-v3` → 10 `-v3.wav` y 9 `-v2.wav`. `git status` no debe
  mostrar cambios en `rainmeter/LCARS/@Resources/Sounds/`.

- [x] **Paso 6: commit.** Agregar `preview/` a `.gitignore`.

```bash
git add tools/make_sounds.py .gitignore
git commit -m "feat: add a v3 sound preview next to the current set"
```

### Tarea 4: documentación y cierre

**Archivos:** modificar `README.md` (sección Install), `context/specs/2026-12-06-fase2-design.md` (estado del
sub-proyecto 1), `context/decisions/log.md` (modo elegido), `context/handoff/handoff-002-cierre-fase1-y-fase2.md`.

- [x] **Paso 1: README.** Después del paso 5 de Install, agregar:

```markdown
6. Optional, for Bluetooth headphones or speakers that swallow the start of short sounds after a silence:
   `powershell -ExecutionPolicy Bypass -File tools\install-soundkeeper.ps1` installs
   [Sound Keeper](https://github.com/vrubleg/soundkeeper) 1.3.6 (sha256 and signature checked, no admin) and starts
   it with each sign-in. `-Check` verifies it, `-Remove` uninstalls it.
```

Y en Customize: `- **Sounds:** … Preview the v3 set with python tools/make_sounds.py --preview preview/sounds-v3.`

- [x] **Paso 2: verificación final (`verify-and-stop`).** `install-soundkeeper.ps1 -Check` → 0;
  `make_sounds.py --selftest` → ok; `medir.ps1 -Seconds 60` → ≤ 40 MB privados, < 1 % CPU; Alonso confirmó el
  primer sonido en los dos JBL (Tarea 2).
- [x] **Paso 3: anotar** el modo final y las mediciones en `decisions/log.md` y en el handoff; marcar el
  sub-proyecto 1 como hecho en la spec. Commit `docs: close phase 2 audio sub-project`.
