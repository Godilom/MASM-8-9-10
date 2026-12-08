.586
.model flat, stdcall
.stack 4096

ExitProcess PROTO, dwExitCode:DWORD
LoadLibraryA PROTO, lpLibFileName:DWORD
GetProcAddress PROTO, hModule:DWORD, lpProcName:DWORD
FreeLibrary PROTO, hLibModule:DWORD
DelBlanks PROTO, pStr:DWORD, newLen:DWORD

includelib delblanks.lib

.data
str1     DB 'mama   myla    ramu', 0
len1     DD 15
str2     DB 'ya   lyublyu  assembler', 0
len2     DD 19
dllName  DB 'delblanks.dll', 0
funcName DB 'DelBlanks', 0
hLib     DD 0
pFunc    DD 0
res1     DD 0
res2     DD 0

.code
main:
  INVOKE DelBlanks, OFFSET str1, len1
  mov res1, eax

  INVOKE LoadLibraryA, OFFSET dllName
  mov hLib, eax
  cmp eax, 0
  je finish
  INVOKE GetProcAddress, hLib, OFFSET funcName
  mov pFunc, eax
  cmp eax, 0
  je free_lib
  push len2
  push OFFSET str2
  call pFunc
  mov res2, eax
free_lib:
  INVOKE FreeLibrary, hLib

finish:
  mov eax, res1
  mov ebx, 10
  mul ebx
  add eax, res2
  INVOKE ExitProcess, eax
END main
