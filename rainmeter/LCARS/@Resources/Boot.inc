; Boot fade: each skin sets BootDelay (ms) and calls [!CommandMeasure mBoot "Execute 1"] on refresh.
; Fade runs one step behind the variable (the option is re-read after it runs), so 9 steps reach 255.
[mBoot]
Measure=Plugin
Plugin=ActionTimer
ActionList1=Wait #BootDelay# | Repeat Fade,40,9
Fade=[!SetVariable A "(Clamp(#A#+32,0,255))"][!UpdateMeasure mBoot][!SetTransparency "#A#"]
DynamicVariables=1
