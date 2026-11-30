; Задание 1. Вывод сообщения (программа 1.ASM)
include 'win32ax.inc'
.data
Caption db 'Учебная практика.',0
Text    db 'Поздравляю!',0
.code
start:
invoke MessageBox,0,Text,Caption,MB_OK
invoke ExitProcess,0
.end start
