; Задание 3. Просмотр памяти: два dword массива A в шестнадцатеричном виде
include 'win32ax.inc'
.data
Cap1   db 'Вывод байтов',0
formx  db '%lx%lx',0
result db 17 dup(0)   ; было 9 - переполнение: wsprintf пишет 16 символов и 0
A db 0FFh,1h,'/','R','5','*',56,78,'0',1,2,3,4,6,7,8,9,0
.code
start:
invoke wsprintf,result,formx,dword[A],dword[A+4]
invoke MessageBox,0,result,Cap1,MB_OK   ; 522f01ff4e382a35
invoke ExitProcess,0
.end start
