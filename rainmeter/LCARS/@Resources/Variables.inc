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
Track=1A1A2E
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
