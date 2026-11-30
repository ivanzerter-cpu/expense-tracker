; Задание 3.1. Вывод 16 бит (word)
include 'win32ax.inc'
.data
Cap1   db 'Вывод слова',0
formw  db 'Слово: %04x',0
result db 17 dup(0)
A db 0FFh,1h,'/','R'
.code
start:
movzx eax, word [A]              ; 01FFh -> EAX = 000001FFh
invoke wsprintf,result,formw,eax
invoke MessageBox,0,result,Cap1,MB_OK
invoke ExitProcess,0
.end start
