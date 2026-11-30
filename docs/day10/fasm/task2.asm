; Задание 2. Собственный пример вывода сообщения
include 'win32ax.inc'
.data
Caption db 'Трекер расходов',0
Text    db 'Учебная практика по ПМ.01',13,10,'Студент: Симонов И. Р.',0
.code
start:
invoke MessageBox,0,Text,Caption,MB_OK+MB_ICONINFORMATION
invoke ExitProcess,0
.end start
