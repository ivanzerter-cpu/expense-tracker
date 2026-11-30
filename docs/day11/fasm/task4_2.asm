; Задание 4.2. «Учиться, учиться, учиться!»
include 'win32ax.inc'
.data
Caption db 'Учиться, учиться, учиться!',0
Text    db 'Практика по ПМ.01 пройдена:',13,\
           '1. Спроектировано приложение «Трекер расходов».',13,\
           '2. Реализованы SQLite, отчёты и диаграмма.',13,\
           '3. Изучены основы FASM и Windows API.',13,\
           'Продолжаю учиться!',0
.code
start:
invoke MessageBox,0,Text,Caption,MB_OK
invoke ExitProcess,0
.end start
