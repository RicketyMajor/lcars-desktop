# Punto de partida (máquina de Alonso, 2026-12-05)

- Windows 11 Pro 25H2, build 26200.7171 · i5-12400 · 16 GB RAM · RTX 3060 · 1 monitor 1920×1080 @ 74 Hz (Samsung).
- Modo oscuro (apps y sistema), transparencia desactivada, color de acento sin aplicar a la barra.
- Instalado: **StartAllBack 3.9.29** (a desinstalar), **Wallpaper Engine**. No instalados: Windhawk, Rainmeter, Open-Shell.
- `winget` v1.29 disponible. Sin scoop.

## Configuración de StartAllBack (`HKCU\Software\StartIsBack`)

Casi todo por defecto: sin estilos ni orbe custom.

| Valor | Dato | Lectura |
|---|---|---|
| `FatTaskbar` | 1 | barra gruesa |
| `TaskbarCenterIcons` | 2 | íconos centrados |
| `TaskbarGrouping` | 1 | agrupar botones |
| `TaskbarLargerIcons` / `TaskbarSpacierIcons` | 0 / 0 | tamaño normal |
| `TaskbarTranslucentEffect` | 0 | sin translucidez |
| `Start_MinMFU` | 3 | pocos "más usados" en Inicio |
| `TaskbarStyle`, `OrbBitmap`, `AlterStyle` | vacío | estilo por defecto |

Respaldo: `reg export HKCU\Software\StartIsBack` antes de desinstalar (pendiente).
