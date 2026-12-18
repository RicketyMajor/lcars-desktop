# Auditoría de Sound Keeper (mantener despierta la salida Bluetooth) antes de instalar

> Receta: `~/.claude/recetas/auditar-terceros.md`, adaptada a un binario portable sin instalador (pasos 0, 1, 3, 4,
> 5, 7, 8 y 10; el 2 y el 6 solo en lo que aplica). Fecha: 2026-12-06. **No se instaló ni se ejecutó nada**: el
> `.7z` se descargó a una carpeta vacía del scratchpad solo para calcular hashes y leer la firma y los metadatos.
> Equipo: Windows 11 Pro 25H2 (26200), escritorio con adaptador **Barrot Bluetooth 5.4** (USB `VID_33FA&PID_0010`,
> driver 17.55.6.566), salidas JBL Tune 770NC (audífonos) y JBL Go 3 (parlante).

## Veredicto: `condicional`

No encontré bloqueantes, así que no hizo falta el verificador independiente del paso 8. Es la herramienta más madura
del nicho: lleva 12 años, tiene 624★ y binarios firmados, no usa la red ni el registro y no se autoactualiza. Las
condiciones vienen del efecto que busca: un flujo de audio permanente gasta batería en los JBL, impide la suspensión
automática de Windows 11 y, si se activa la sonoridad, puede volverse audible. Además, el modo por defecto podría no
bastar si el JBL detecta silencio por su cuenta.

### Comando exacto de instalación (PowerShell, usuario normal, sin UAC)

```powershell
$dir = "$HOME\.cache\finalistas\soundkeeper"
New-Item -ItemType Directory -Force $dir | Out-Null
$arc = Join-Path $dir 'soundkeeper_v1.3.6.7z'
Invoke-WebRequest -Uri 'https://veg.by/files/winsoft/soundkeeper_v1.3.6.7z' -OutFile $arc
if ((Get-FileHash $arc -Algorithm SHA256).Hash -ne '50373FFD393E3EDC7658528392AF51F63D9B83108C8F8C6A462BE4DD8280CD7B') { throw 'sha256 del 7z no coincide' }
tar -xf $arc -C $dir SoundKeeper64.exe ReadMe.txt   # tar de Windows (bsdtar 3.8.1) lee 7z
Remove-Item $arc
$exe = Join-Path $dir 'SoundKeeper64.exe'
if ((Get-FileHash $exe -Algorithm SHA256).Hash -ne '51D0E490EFDB009A08D3CC2EB40869CE138E01F76ADA866BDF0D8B45FEE806EC') { throw 'sha256 del exe no coincide' }
$sig = Get-AuthenticodeSignature $exe
if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notlike 'CN=Evgenij Vrublevskij,*') { throw 'firma no válida' }

# Autoarranque: acceso directo en shell:startup (ruta entre comillas: ver condición 5)
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'Sound Keeper.lnk'
$sc = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
$sc.TargetPath = $exe; $sc.Arguments = 'sleepy'; $sc.WorkingDirectory = $dir; $sc.Save()

# Arrancarlo ya, fuera del árbol de procesos de la sesión (T120)
Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = "`"$exe`" sleepy" } | Out-Null
```

Los dos comandos de verificación (`tar` con miembros y `Get-FileHash`/`Get-AuthenticodeSignature`) se probaron sobre
la descarga del scratchpad. **No** uses `winget install SoundKeeper`: en winget, el único paquete con ese nombre es
`Deimz.SoundKeeper` 1.1.0, un proyecto **distinto** en Python publicado el 2026-12-01 (ver Alternativas).

**Desinstalar**:

```powershell
& "$HOME\.cache\finalistas\soundkeeper\SoundKeeper64.exe" kill   # otra instancia avisa a la que corre y sale
Remove-Item (Join-Path ([Environment]::GetFolderPath('Startup')) 'Sound Keeper.lnk')
Remove-Item -Recurse "$HOME\.cache\finalistas\soundkeeper"
```

No deja nada en el registro, en servicios ni en tareas programadas (paso 4).

### Condiciones

1. **Versión fija**: 1.3.6 desde la URL con versión y con los dos sha256 de arriba, más la firma. No hay
   checksums oficiales ni atestación, así que los hashes son los nuestros (descarga del 2026-12-06). Para
   actualizar, leer `git diff v1.3.6..<tag nuevo>` y recalcular.
2. **Modo `Primary`** (el que trae por defecto; no `All`): mantiene solo la salida predeterminada y la sigue
   cuando cambia (`CSoundKeeper.cpp:343`). Con `All` los dos JBL quedarían transmitiendo y gastando batería.
3. **`sleepy`** (= `SleepLD`): deja de transmitir cuando la sesión está bloqueada o la pantalla apagada (15 min
   en este equipo). Así los JBL pueden dormir de noche, y además corrige el problema conocido del README («el
   audio impide la suspensión automática en Windows 11»). Hoy ese problema no afecta: el plan *Alto rendimiento*
   tiene «Suspender después de» = nunca.
4. **Probar el modo en escalera** con cada JBL (protocolo abajo): primero el de por defecto (`Fluctuate`), luego
   `sine -f 5 -a 1` y luego `pink -a 0.1`. Para cambiar de modo basta con arrancar otra instancia: detiene a la
   anterior (`CSoundKeeper.cpp:1078-1103`). Lo que funcione va como argumento del acceso directo.
5. **Ruta y argumentos entre comillas**: los ajustes se buscan con `strstr` sobre el nombre del exe y la línea de
   comandos, en minúsculas (`CSoundKeeper.cpp:897-955`, `:976-1011`). Si la ruta tiene espacios y va sin
   comillas, palabras de la ruta como «all» o «sleep» se leerían como ajustes.
6. **Desactivar la «Ecualización de sonoridad»** (mejoras de audio) en los JBL: amplifica el flujo inaudible y un
   usuario oyó un pitido agudo por Bluetooth ([comentario #177](https://veg.by/en/projects/soundkeeper/comment-page-4/)).

## Por qué Sound Keeper (y qué modo sirve para Bluetooth)

Según el autor, el problema depende **del driver**, no del parlante: algunos drivers se pasan de listos y se duermen
cuando no hay flujos de audio. Él mismo usa Sound Keeper con sus audífonos Bluetooth
([#519](https://veg.by/en/projects/soundkeeper/comment-page-11/)). Hay dos capas que pueden comerse el primer sonido,
y cada modo cubre una:

| Modo | Qué emite | Despierta a Windows (audiodg + A2DP) | Despierta a un DSP que detecta silencio |
|---|---|---|---|
| `OpenOnly` | abre la salida, no transmite | a veces (solo si el problema es del driver) | no |
| `Zero` | ceros (`AUDCLNT_BUFFERFLAGS_SILENT`) | sí | **no** |
| `Fluctuate` (por defecto) | ceros + la muestra mínima no nula (1/32767 o 1/8388607) 50 veces por segundo, alternando signo (`CSoundSession.cpp:643-671`) | sí | a veces: el autor dice que esa amplitud «no basta para algunos drivers o hardware» ([#241](https://veg.by/en/projects/soundkeeper/comment-page-5/)) |
| `Sine` | senoidal, por defecto 1 Hz al 1 % | sí | sí, si la frecuencia cae en la banda del equipo |
| `White`/`Brown`/`Pink` | ruido, por defecto al 1 % (inaudible al 0,1 %) | sí | sí: cubre toda la banda |

Lectura para este caso:
- El experimento de esta sesión con ceros «pareció no funcionar». Si se confirma, la culpa sería de una detección
  de silencio en el JBL y no solo de Windows: ahí `Zero` y `OpenOnly` no sirven.
- `Fluctuate` es frágil en Bluetooth (inferencia, sin comprobar). Un bit menos significativo puede perderse si
  Windows aplica el volumen por software (sin volumen absoluto AVRCP) o en la cuantización de SBC/AAC.
- Casos reales parecidos:
  - HyperX Cloud III S Wireless (el DSP se dormía y se cortaban las notificaciones de Windows y Telegram): se
    arregló con `SineF5A1 -l 1 -w 3` ([#541](https://veg.by/en/projects/soundkeeper/comment-page-11/)).
  - JBL Go (el primero, que responde de 180 Hz a 20 kHz): solo funcionó `SineF250A5L0.1W60`, porque las
    frecuencias graves no le llegan ([#438](https://veg.by/en/projects/soundkeeper/comment-page-9/)).
  - El **JBL Go 3** responde de 110 Hz a 20 kHz
    ([ficha JBL](https://www.jbl.com/on/demandware.static/-/Sites-masterCatalog_Harman/default/dw67b02a10/pdfs/JBL_Go3_SpecSheet_English.pdf)),
    así que una senoidal de 5 Hz quizá no le cuente como señal. Por eso el tercer escalón es ruido rosa al 0,1 %.
  - El Tune 770NC responde de 20 Hz a 20 kHz.
- Contraejemplo: con parlantes Xiaomi y un driver Intel, ningún modo evitó el apagado a los 15 min, ni siquiera
  `SineF100A100` audible ([#415-419](https://veg.by/en/projects/soundkeeper/comment-page-9/)). No está
  garantizado.

**Protocolo de prueba** (para la sesión que instale, con el escritorio libre):
1. Pasar 2 minutos o más en silencio total. `Get-Process audiodg` no debería aparecer sin Sound Keeper y sí con él.
2. Reproducir el sonido más corto:
   `(New-Object Media.SoundPlayer "$PWD\rainmeter\LCARS\@Resources\Sounds\hover.wav").PlaySync()` (22 ms).
3. Repetir con `click.wav` (55 ms) y con cada JBL como salida predeterminada. Si se oye, ese modo sirve. Si no,
   pasar al siguiente escalón.
4. En los modos audibles, comprobar con audífonos y la sala en silencio que no se oiga nada.

## Hallazgos por paso

| Paso | Hallazgo | Estado |
|---|---|---|
| 1 · Versión | Tag `v1.3.6` (2026-06-08, ~6 meses), commit `4f1e662ebaf9598b60f94439ef7ac2c6838d3d66` (`git rev-parse HEAD` del clon `--depth 1`). Sin releases en GitHub: los binarios salen de [veg.by](https://veg.by/en/projects/soundkeeper/). `soundkeeper.7z` redirige (302) a `soundkeeper_v1.3.6.7z` (93 389 bytes, `Last-Modified` 2026-06-08 12:38:52 GMT). Las versiones viejas siguen publicadas (`_v1.3.5.7z` responde 200), así que la URL con versión sirve para fijarla. | confirmado |
| 1 · Hashes | `.7z` `50373ffd…80cd7b`; `SoundKeeper64.exe` (39 888 B) `51d0e490efdb009a08d3cc2eb40869ce138e01f76ada866bdf0d8b45fee806ec`; 32 bits `ed0d0868…81ec0`; ARM64 `d76144c1…210fc`. `ReadMe.txt` del `.7z` idéntico al del tag. | confirmado |
| 1 · Binario = código | No hay atestación ni build reproducible. Coinciden la versión del recurso (`ProductVersion 1.3.6.0`, `FileVersion 2026.6.8.1`) y `BuildInfo.hpp` del tag (1.3.6, build 1, 2026-06-08). No es una prueba criptográfica. | sin comprobar |
| 1 · Avisos | `security-advisories` vacío. 8 issues abiertos, ninguno de seguridad (#9: deja de funcionar tras el modo exclusivo en Win10; #25: «se interrumpe periódicamente»). | confirmado |
| Firma | Authenticode **válida**. Firmante `CN=Evgenij Vrublevskij, O=Evgenij Vrublevskij, L=Helsinki, C=FI`; emisor `Microsoft ID Verified CS EOC CA 04` (firma de Microsoft con identidad verificada; certificado de 3 días, del 2026-06-06 al 2026-06-09); con sello de tiempo de Microsoft, así que la firma sigue valiendo aunque el certificado haya vencido. Huella `80C6208249F407AFB232F0730657A26BA4B42FEA`. El autor firma desde el 2024-11-12. | confirmado |
| 2 · Lo que se ejecuta solo | Nada: no hay instalador, servicio ni tarea. Sin interfaz. Sale con `kill` (evento con nombre `SoundKeeperStopEvent` + mutex `SoundKeeperMutex`, en el espacio de la sesión, sin `Global\`) o matando el proceso. Solo arranca con la sesión si se pone un acceso directo en `shell:startup`, cosa que hacemos nosotros. | confirmado |
| 3 · Red | Ninguna. El código no tiene `winhttp`, `wininet`, sockets ni URLs. El binario importa solo `msvcrt`, `AVRT`, `ntdll`, `KERNEL32`, `USER32` y `ole32`, más `powrprof.dll` y `wtsapi32.dll` cargadas en tiempo de ejecución (`CSoundKeeper.cpp:65`, `:199`) para los avisos de energía y de sesión. No busca actualizaciones. | confirmado |
| 4 · Escrituras | Ninguna fuera de la memoria: ni `Reg*`, ni `CreateFile`/`WriteFile`, ni `CreateProcess`/`ShellExecute` en el código, y tampoco en la tabla de importaciones. El único `MessageBoxA` es para errores de COM o WASAPI. | confirmado |
| 5 · Autoactualización | No tiene. Dependencias: solo DLLs de Windows; el CRT va enlazado contra `msvcrt` del sistema. | confirmado |
| 6 · Texto para agentes | No aplica (binario). `ReadMe.txt` leído entero: nada dirigido a agentes. | confirmado |
| 7 · Licencia | MIT en `License.md` y SPDX `MIT` en GitHub; coinciden. Sin riders ni edición Pro. | confirmado |
| Mantenedor y actividad | Evgeny Vrublevsky (`vrubleg`): 221 de 223 commits, mantenedor único. Proyecto desde 2014, en GitHub desde 2020-10-29. 624★, 35 forks. Último commit 2026-06-14 en `master`, posterior a 1.3.6 y sin publicar: marcar salidas con «!». Identidad respaldada por la firma de Microsoft. | confirmado |
| Costo | Según el autor: 0,004 % de CPU y 1636 KB de memoria privada (v1.3, en un i5-4460; [tabla](https://veg.by/en/projects/soundkeeper/)). En Win11 usa un búfer de 1000 ms y despierta cada ~750 ms (`CSoundSession.cpp:392`, `:483`), con MMCSS «Audio». Costo indirecto: `audiodg` queda siempre activo (sin medir) y la radio Bluetooth transmite todo el tiempo. El autor confirma que los audífonos gastan como si sonara música ([#515](https://veg.by/en/projects/soundkeeper/comment-page-11/)). | confirmado (cifras del autor, sin medir aquí) |
| Modo exclusivo / juegos | Si un juego toma la salida en modo exclusivo (WASAPI o ASIO), espera a que la suelte (`CSoundSession.cpp:282-293`, `:827`). | confirmado (código) |

## Soluciones nativas de Windows y de los drivers (evidencia)

- **No encontré ninguna clave documentada** que fije cuándo Windows suspende el flujo A2DP (AVDTP suspend) de
  `BthA2dp`. La búsqueda no dio nada de Microsoft.
- **Temporizador de inactividad de PortCls** (`PowerSettings\ConservationIdleTime`, `PerformanceIdleTime`,
  `IdlePowerState`): según
  [Microsoft](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/audio-device-class-inactivity-timer-implementation),
  si no están en el registro el temporizador queda **desactivado**. En este equipo los dispositivos
  `Microsoft Bluetooth A2dp Source` (`…\Class\{4d36e96c-…}\0006` y `\0008`) **no tienen** `PowerSettings`
  (lectura del registro, sin cambios). No es la causa y no hay nada que ajustar.
- **«Permitir que el equipo apague este dispositivo»** en el adaptador: el Barrot 5.4 no aparece en
  `MSPower_DeviceEnable`, o sea que no ofrece esa casilla. El consejo típico
  ([ejemplo](https://thetechrack.com/en/articles/bluetooth-headphones-cutting-out-windows-11/)) no aplica.
- **Suspensión selectiva de USB**: activada en el plan actual (índice 1 en corriente alterna). Apagarla es una
  prueba barata y reversible:
  `powercfg /setacvalueindex SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0`
  y luego `powercfg /setactive SCHEME_CURRENT`. Pero no hay evidencia de que sea la causa: el enlace sigue
  conectado y lo que se duerme es el flujo. `sin comprobar`.
- **Telefonía manos libres (HFP)**: desactivarla evita los cambios de perfil A2DP↔HFP, que cortan 1–2 s
  ([guía](https://speakerkeepalive.com/guides/windows-11-bluetooth-audio-stutter), escrita por quien vende un
  *keep-alive*, así que puede estar sesgada). Es otro problema, no el del primer sonido.
- **JBL**: ni las fichas ni las guías rápidas del
  [Tune 770NC](https://support.jbl.com/on/demandware.static/-/Sites-masterCatalog_Harman/default/dw909d0805/pdfs/JBL%20Tune%20770NC_Specsheet_EN.pdf)
  (Bluetooth 5.3, A2DP 1.4, «LE Audio» con asterisco) ni las del Go 3 (Bluetooth 5.1, A2DP 1.3) documentan un
  ajuste para que el amplificador o el DSP no se duerman. `sin comprobar` en la app JBL Headphones.
- Conclusión: no hay arreglo nativo con evidencia; mantener vivo el flujo es la solución estándar.

## Alternativas

| Opción | Licencia · estado (2026-12-06) | Veredicto |
|---|---|---|
| `PlayLoop` de Rainmeter (ya instalado) | GPL-2.0 | **No**: «solo se puede manejar un sonido a la vez en todo Rainmeter; reproducir un sonido en cualquier skin detiene los demás» ([docs](https://docs.rainmeter.net/manual/bangs/)). Cada `ClickPlay`/`HoverPlay` cortaría el bucle. |
| Script de PowerShell oculto con `Media.SoundPlayer.PlayLooping()` y un WAV no nulo (5 Hz al 1 % o ruido rosa al 0,1 %, generado por `make_sounds.py`) | Nativo, sin terceros | **Plan B**: no instala nada, pero deja un `powershell.exe` residente (decenas de MB, sin medir), no sigue los cambios de salida y no maneja el modo exclusivo. Es como el experimento de esta sesión, pero con señal en vez de ceros. |
| [SunsetQuest/SpeakerAwake](https://github.com/SunsetQuest/SpeakerAwake) | MIT · C# · 5★ · una sola release (v1.0.0, 2025-12-17) | Posible, pero inmaduro. Por defecto 20 Hz al 2 %, por debajo de la banda del Go 3. |
| [Deimz/SoundKeeper](https://github.com/Deimz/SoundKeeper) (`winget`: `Deimz.SoundKeeper`) | MIT · Python · 14★ · v1.1.0 del 2026-12-01 | **No por ahora**: la release tiene 5 días (la receta pide 2 semanas o más) y se confunde por el nombre con el de vrubleg. |
| [TronMach/Continuous-Silence-2](https://github.com/TronMach/Continuous-Silence-2), [mdsajedul/KeepSpeakerOn](https://github.com/mdsajedul/KeepSpeakerOn), [Helloqiyuan/SoundKeeper](https://github.com/Helloqiyuan/SoundKeeper) | MIT · 0–1★ · creados entre 2026-09 y 2026-12 | No: demasiado nuevos y sin historial. |

## No comprobado

- Que el binario salga exactamente del commit `4f1e662` (no hay atestación).
- Qué modo funciona con cada JBL: hay que hacer la prueba de la condición 4. Tampoco se sabe si el JBL Go 3
  descarta las señales por debajo de 110 Hz.
- Si este equipo aplica volumen por software o absoluto (AVRCP) a cada JBL, que decide si `Fluctuate` sobrevive.
- El costo real de `audiodg` activo y el consumo extra de batería de cada JBL.
- Si el experimento con ceros de esta sesión falló por el JBL o por el propio experimento (huecos en el bucle,
  proceso terminado).
- Si la suspensión selectiva de USB del adaptador Barrot influye.
