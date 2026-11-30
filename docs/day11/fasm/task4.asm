; Задание 4. PE-программа с явными секциями и таблицей импорта
format PE GUI 4.0
include 'win32ax.inc'
entry start

section '.data' data readable writeable
  Caption db 'Моя программа.',0
  Text    db 'Программировать на Ассемблере на FASM - это классно!',0

section '.code' code readable executable
start:
  invoke MessageBox,0,Text,Caption,MB_OK
  invoke ExitProcess,0

section '.idata' import data readable writeable
  library KERNEL32,'KERNEL32.DLL',\
          USER32,'USER32.DLL'
  import KERNEL32, ExitProcess,'ExitProcess'
  import USER32, MessageBox,'MessageBoxA'
