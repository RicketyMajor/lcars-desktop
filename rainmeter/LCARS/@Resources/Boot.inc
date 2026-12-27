; Boot fade: each skin sets BootDelay (ms) and calls [!CommandMeasure mBoot "Execute 1"] on refresh.
; Fixed steps on purpose: ActionTimer does not re-read variables while a list runs, so a fade driven by a
; variable kept applying the first value (0) and left every skin invisible.
; Needs FadeDuration=0 for each skin (set in the layout): Rainmeter's own show fade otherwise races this one while
; several skins load and leaves some half transparent.
[mBoot]
Measure=Plugin
Plugin=ActionTimer
ActionList1=Wait #BootDelay# | T1 | Wait 40 | T2 | Wait 40 | T3 | Wait 40 | T4 | Wait 40 | T5 | Wait 40 | T6 | Wait 40 | T7 | Wait 40 | T8
T1=[!SetTransparency 32]
T2=[!SetTransparency 64]
T3=[!SetTransparency 96]
T4=[!SetTransparency 128]
T5=[!SetTransparency 160]
T6=[!SetTransparency 192]
T7=[!SetTransparency 224]
T8=[!SetTransparency 255]
