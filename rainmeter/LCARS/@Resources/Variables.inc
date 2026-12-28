; LCARS suite: shared palette, geometry and switches. Palette: TNG, from joernweissenborn/lcars (MIT).
[Variables]
; frame and elbows
Gold=FFCC66
Carrot=FF9933
Peach=FF9966
; navigation and launchers
Lilac=CC99CC
Melrose=9999FF
Hopbush=CC6699
; data
Sky=99CCFF
Bell=9999CC
; alerts
Warn=CC6666
Red=EE1100
; text on black, text on color blocks, empty bar track
Text=FF9900
Ink=000000
Track=26263F
Hover=FFFFFF
Font=Antonio

; geometry at 1920x1080 (inner elbow radius = half the outer one)
ColW=150
BarH=28
Gap=4
R=40
Ri=20
HeadY=92
LowY=124
ElbowX=560
ColTop=260
; top of the Column skin: ColTop + 2 gaps + 10 launchers of 44 px - last gap
ColY=704

; sounds. Set HoverPlay= (empty) to silence hover chirps.
Snd=#@#Sounds\
HoverPlay=[Play "#@#Sounds\hover.wav"]
ClickPlay=[Play "#@#Sounds\click.wav"]

; ambient readouts (Ambient skin): 0 unloads it
Ambient=1

; center bay (Bay + Core skins): bracket geometry, Bay's top-left corner on screen at (190,192): 40 px from the frame
BayColW=90
BayBarH=20
BayR=30
BayRi=15
BayH=808
BayStub=130
; idle trace color on the Core board (3:1 on black: idle reads as connected, not missing)
Dim=555580
; hardware labels on the Core board: edit them for your PC (the board draws 12 processor threads and 2 DIMMs)
CpuName=I5-12400 [\x00B7] 12 THREADS
RamName=DIMM 1-2 [\x00B7] 16 GB
GpuName=RTX 3060 [\x00B7] 12 GB
NetName=ETHERNET [\x00B7] 1 GBPS
; Core thresholds: traces light at *Busy (%, bytes/s); alerts start above *On and clear below *Off (%, degrees C)
CpuBusy=20
GpuBusy=20
RamBusy=75
NetBusy=102400
CpuOn=90
CpuOff=85
RamOn=90
RamOff=85
DiskOn=90
DiskOff=89
TempOn=85
TempOff=80
