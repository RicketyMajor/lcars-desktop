# Spec (borrador): fase 2 y pendientes

> **Reemplazado** el 2026-12-06 por `2026-12-06-fase2-design.md` (diseño aprobado). Se conserva como historia.

> Estado: **borrador**, sin brainstorming todavía · Dueño: Alonso · Actualizado: 2026-12-06
> Base: `2026-12-05-lcars-desktop-design.md` (fase 1 implementada). Antes de planificar esto, pasar por
> `brainstorming` con Alonso y luego `writing-plans`.

## 0. Cerrar la fase 1 (primero, es corto)
- [x] Probar los 9 lanzadores (clic abre la app y suena `click`; hover suena y resalta) y `HoverPlay=` para silenciarlo.
- [x] Escuchar el esquema LCARS en eventos reales: notificación, error, USB conectado/desconectado, vaciar papelera.
- [ ] Reiniciar el PC y comprobar el autoarranque: marco, fundido escalonado, sonido `boot`, barra LCARS.
- [x] Métrica del presupuesto de memoria: **≤ 40 MB de memoria privada** (decidido el 2026-12-06; hoy 18,2 MB).
- [ ] ¿Desinstalar Wallpaper Engine? (se quedó instalado; no corre).

## 1. Menú Inicio con Open-Shell (lo más pedido)
**Qué:** menú clásico de una columna con skin `LCARS.skin7` propia: la banda lateral es una columna-codo, las
entradas son píldoras; tecla Win y botón Inicio abren este menú.
**Hecho a favor:** auditoría `../sources/auditoria-openshell.md` (condicional, sin bloqueantes).
- Instalar: `winget install --id Open-Shell.Open-Shell-Menu --exact --version 4.4.198 --source winget --scope machine --custom "ADDLOCAL=StartMenu"` (elevado) + `winget pin`.
- Condiciones: `reg add "HKLM\SOFTWARE\OpenShell\OpenShell" /v Update /t REG_DWORD /d 0 /f /reg:64` (chequeo
  semanal a api.github.com); dejar `CustomTaskbar` y `EnableStartButton` en 0 (la barra es de Windhawk).
- Formato de skin: `Src/Localization/English/SkinTutorial.html` y `Src/StartMenu/StartMenuDLL/SkinDescription7.txt`
  del repo de Open-Shell (tag v4.4.198). Admite el codo en la esquina; **no** huecos interiores ni `fullalpha`.
- Las skins van solo en `C:\Program Files\Open-Shell\Skins\` (requiere admin). Compilar con `windres` + `gcc`
  (Strawberry) a un DLL de recursos. Ajustes: `StartMenu.exe -backup <xml>` / `-xml <xml>` → `openshell/settings.xml`.
- Si se reutilizan assets de las skins incluidas, solo para uso gratuito (condición de la auditoría).
**Criterios:** el menú se ve LCARS (codo, píldoras, Antonio); la búsqueda funciona; convive con el Taskbar
Styler; ≤ ~10 MB más.

## 2. Reproductor (Player)
**Qué:** lo que suena en Spotify o Chrome, con reproducir/pausa/siguiente, en el marco.
**Problema:** Rainmeter 4.5.28 no lee la sesión de medios de Windows (SMTC); `NowPlaying` la soporta recién en
**Rainmeter 5.0** (hoy RC). Opciones: esperar la 5.0 estable y auditarla (ojo: su autoactualización ya está
apagada, hay que subir a mano); un plugin SMTC de terceros (auditar); WebNowPlaying (extensión de navegador + plugin).
**Criterios:** título/artista en Antonio, tres botones con sonido, sin costo de CPU en reposo.

## 3. Centro de notificaciones LCARS
Mod `windows-11-notification-center-styler` **1.8** ya auditado (sha256 de la DLL en la tabla de
`../sources/auditoria-windhawk.md`). Agregarlo a `windhawk/install-mods.ps1` con un JSON de tema propio
(colores y Antonio; sin `theme` incluido para no activar estadísticas).

## 4. Pulido
- Animación de arranque tipo "barrido" (las barras aparecen de izquierda a derecha) en vez del fundido.
- Botón Inicio: ocultar el logo de Windows o reemplazarlo (Open-Shell trae botón propio).
- Independencia de resolución: hoy `ColW`, las barras y el gradiente de la barra (`Offset 0.0781`) asumen 1920 px.
- Revisar los sonidos con más uso real (volumen del hover, duración del boot).

## 5. Pedidos nuevos de Alonso (2026-12-06, sesión 002)
- **Centro de la pantalla principal**: el negro se queda, pero el gran vacío del medio pide contenido (en los
  escritorios LCARS de internet hay algo «Star Trek» al centro). Investigación con capturas reales en curso.
- **Segunda pantalla** (antes fuera de alcance): siempre que se detecte un segundo monitor, que tenga su propia skin,
  distinta («extender pantallas»: son diferentes). Idea de Alonso: lo funcional en una y la otra casi 100 % estética y
  ambiental; evaluar de igual a igual con otras opciones.
- **«Más bonita, ojalá volver a Windows 7»**: leído como menú Open-Shell de dos columnas (estilo Windows 7) con skin
  LCARS; investigación en curso.

## Ideas sueltas (sin decidir)
- Proponer el tema LCARS del Taskbar Styler a `ramensoftware/windows-11-taskbar-styling-guide` (revisar licencias).
- Un GIF del arranque para el README.
- Alertas de telemetría con color rojo y sonido `alert` (p. ej. GPU > 85 °C).

## Preguntas abiertas
- [NEEDS CLARIFICATION] ¿Menú Open-Shell de una columna (clásico) o dos columnas (estilo Win7)?
- [NEEDS CLARIFICATION] ¿Esperar Rainmeter 5.0 para el Player o probar un plugin de terceros?
- [NEEDS CLARIFICATION] Métrica del presupuesto de memoria (sección 0).
