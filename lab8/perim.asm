.586
.model flat, stdcall

.code
perimeter PROC C
  push ebp
  mov ebp, esp
  fild dword ptr [ebp+8]
  fimul dword ptr [ebp+8]
  fild dword ptr [ebp+12]
  fimul dword ptr [ebp+12]
  faddp st(1), st
  fsqrt
  fiadd dword ptr [ebp+8]
  fiadd dword ptr [ebp+12]
  pop ebp
  ret
perimeter ENDP
END
