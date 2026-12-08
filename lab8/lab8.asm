.586
.model flat, stdcall
.stack 4096

ExitProcess PROTO, dwExitCode:DWORD
perimeter PROTO C

.data
katA1 DD 5
katB1 DD 12
katA2 DD 7
katB2 DD 9
per1  DQ ?
per2  DQ ?
res   DD 0

.code
main:
  push katB1
  push katA1
  call perimeter
  add esp, 8
  fstp per1

  push katB2
  push katA2
  call perimeter
  add esp, 8
  fstp per2

  mov ebx, 0
  fld per1
  fcomp per2
  fstsw ax
  sahf
  je  finish
  ja  first
  mov ebx, 2
  jmp finish

first:
  mov ebx, 1

finish:
  mov res, ebx
  INVOKE ExitProcess, res
END main
