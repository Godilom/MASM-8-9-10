.586
.model flat, stdcall

.code
DllMain PROC hInst:DWORD, reason:DWORD, reserved:DWORD
  mov eax, 1
  ret
DllMain ENDP

DelBlanks PROC pStr:DWORD, newLen:DWORD
  push ebx
  push esi
  push edi
  mov esi, pStr
  mov ecx, 0
len_loop:
  cmp byte ptr [esi+ecx], 0
  je len_done
  inc ecx
  jmp len_loop
len_done:
  cmp ecx, newLen
  jbe fail

pass:
  mov ebx, 0
  mov esi, pStr
scan:
  mov al, [esi]
  cmp al, 0
  je pass_end
  cmp al, ' '
  je next
  cmp byte ptr [esi+1], ' '
  jne next
  cmp byte ptr [esi+2], ' '
  jne next
  lea edi, [esi+3]
run:
  cmp byte ptr [edi], ' '
  jne run_end
  inc edi
  jmp run
run_end:
  cmp byte ptr [edi], 0
  je pass_end
  lea edi, [esi+1]
shift:
  mov al, [edi+1]
  mov [edi], al
  inc edi
  cmp al, 0
  jne shift
  dec ecx
  inc ebx
  cmp ecx, newLen
  je success
  inc esi
skip:
  inc esi
  cmp byte ptr [esi], ' '
  je skip
  jmp scan
next:
  inc esi
  jmp scan
pass_end:
  cmp ebx, 0
  jne pass

fail:
  mov eax, 0
  jmp quit
success:
  mov eax, 1
quit:
  pop edi
  pop esi
  pop ebx
  ret
DelBlanks ENDP
END DllMain
