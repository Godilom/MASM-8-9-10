; Lab 10. Protected mode of Intel x86, variant 8
; Procedure Set_Limit changes the segment limit in a GDT descriptor
; through the descriptor Gdt_Alias (GDT as a data segment).
; The new limit is read by LSL and printed in real mode by DOS.
; Build in DOSBox (COM file):
;   tasm lab10.asm
;   tlink lab10.obj /t
.386p

Gdt_Descriptor STRUC
  Seg_Limit     dw 0
  Base_Lo_Word  dw 0
  Base_Hi_Byte  db 0
  Acces_Rights  db 0
                db 0
  Base_Top_Byte db 0
Gdt_Descriptor ENDS

Idt_Descriptor STRUC
  Int_Offset    dw 0
  Int_Selector  dw 0
                db 0
  Access        db 0
                dw 0
Idt_Descriptor ENDS

Code_Seg_Access EQU 10011011b
Data_Seg_Access EQU 10010011b
Disable_Bit20   EQU 11011101b
Enable_Bit20    EQU 11011111b
Port_A          EQU 060h
Status_Port     EQU 064h
Cmos_Port       EQU 070h

FILLDESCR MACRO Seg_Addr, Offset_Addr, Descr
  xor edx, edx
  xor ecx, ecx
  mov dx, Seg_Addr
  mov cx, offset Offset_Addr
  call Form_32Bit_Address
  mov &Descr.Base_Lo_Word, dx
  mov &Descr.Base_Hi_Byte, cl
  mov &Descr.Base_Top_Byte, ch
ENDM

CSEG SEGMENT para USE16 public 'code'
  ASSUME cs:Cseg, ds:Cseg
  ORG 100h
Start:
  jmp Main

  EVEN
Gdt label word
Gdt_Desc    EQU $-Gdt
Gdt1        Gdt_Descriptor <Gdt_Leng,,,Data_Seg_Access,>
Cs_Code     EQU $-Gdt
Gdt2        Gdt_Descriptor <Cseg_Leng,,,Code_Seg_Access,>
Cs_Data     EQU $-Gdt
Gdt3        Gdt_Descriptor <0FFFFh,,,Data_Seg_Access,>
Idt_Pointer Gdt_Descriptor <Idt_Leng-1,,,Data_Seg_Access>
Idt_Real    Gdt_Descriptor <3FFh,,,Data_Seg_Access>
Video_Desc  EQU $-Gdt
GdtB800     Gdt_Descriptor <1000h,8000h,0Bh,Data_Seg_Access>
Gdt_Alias   EQU $-Gdt
GdtAlias    Gdt_Descriptor <Gdt_Leng-1,,,Data_Seg_Access>
Gdt_Leng    EQU $-Gdt

  EVEN
Idt label word
ex0   Idt_Descriptor <offset ex0_proc,Cs_Code,0,10000111b,0>
ex1   Idt_Descriptor <offset ex1_proc,Cs_Code,0,10000111b,0>
ex2   Idt_Descriptor <offset ex2_proc,Cs_Code,0,10000110b,0>
ex3   Idt_Descriptor <offset ex3_proc,Cs_Code,0,10000111b,0>
ex4   Idt_Descriptor <offset ex4_proc,Cs_Code,0,10000111b,0>
ex5   Idt_Descriptor <offset ex5_proc,Cs_Code,0,10000111b,0>
ex6   Idt_Descriptor <offset ex6_proc,Cs_Code,0,10000111b,0>
ex7   Idt_Descriptor <offset ex7_proc,Cs_Code,0,10000111b,0>
ex8   Idt_Descriptor <offset ex8_proc,Cs_Code,0,10000111b,0>
ex9   Idt_Descriptor <offset ex9_proc,Cs_Code,0,10000111b,0>
ex10  Idt_Descriptor <offset ex10_proc,Cs_Code,0,10000111b,0>
ex11  Idt_Descriptor <offset ex11_proc,Cs_Code,0,10000111b,0>
ex12  Idt_Descriptor <offset ex12_proc,Cs_Code,0,10000111b,0>
ex13  Idt_Descriptor <offset ex13_proc,Cs_Code,0,10000111b,0>
ex14  Idt_Descriptor <offset ex14_proc,Cs_Code,0,10000111b,0>
ex15  Idt_Descriptor <offset ex15_proc,Cs_Code,0,10000111b,0>
ex16  Idt_Descriptor <offset ex16_proc,Cs_Code,0,10000111b,0>
      Idt_Descriptor 22 dup(<>)
Int39 Idt_Descriptor <offset Int10_Proc,Cs_Code,0,10000110b,0>
Idt_Leng EQU $-Idt

Mess         db 'Protected Mode$'
Len          dw 14
Gate_Failure db 'Error open A20$'
Old_Limit    dw 0
New_Limit    dw 0
Msg_Limit    db 'Variant 8: limit of Video_Desc changed in protected mode', 13, 10
             db 'Old limit (LSL): '
Old_Hex      db '0000h', 13, 10
             db 'New limit (LSL): '
New_Hex      db '0000h', 13, 10, '$'

Main:
  FillDescr cs, Gdt, Gdt1
  FillDescr cs, 0, Gdt2
  FillDescr cs, 0, Gdt3
  FillDescr cs, Idt, Idt_Pointer
  FillDescr cs, Gdt, GdtAlias
  cli
  mov al, 8Fh
  out Cmos_Port, al
  jmp short $+2
  mov al, 5
  out Cmos_Port+1, al

  mov ah, Enable_Bit20
  call Gate_A20
  or al, al
  jz A20_Opened
  mov dx, offset Gate_Failure
  mov ah, 9
  int 21h
  sti
  int 20h
A20_Opened:
  lea di, Real_CS
  mov word ptr cs:[di], cs
  lgdt Gdt1
  lidt Idt_Pointer
  mov eax, cr0
  or eax, 1
  mov cr0, eax

  db 0EAh
  dw offset Protect
  dw Cs_Code

Protect:
  mov ax, Cs_Data
  mov ss, ax
  mov ds, ax
  mov es, ax
  call My_Proc

  mov bx, Video_Desc
  lsl ax, bx
  mov Old_Limit, ax
  mov bx, Video_Desc
  mov ax, 0F9Fh
  call Set_Limit
  lsl ax, bx
  mov New_Limit, ax

  cli
  mov eax, cr0
  and eax, 0FFFEh
  mov cr0, eax

  db 0EAh
  dw offset Real
Real_CS dw ?

Real:
  lidt Idt_Real
  mov dx, cs
  mov ds, dx
  mov ss, dx
  mov ah, Disable_Bit20
  call Gate_A20
  sti

  mov ax, Old_Limit
  lea di, Old_Hex
  call Hex_Word
  mov ax, New_Limit
  lea di, New_Hex
  call Hex_Word
  mov dx, offset Msg_Limit
  mov ah, 9
  int 21h
  int 20h

ex0_proc:  iret
ex1_proc:  iret
ex2_proc:  iret
ex3_proc:  iret
ex4_proc:  iret
ex5_proc:  iret
ex6_proc:  iret
ex7_proc:  iret
ex8_proc:  iret
ex9_proc:  iret
ex10_proc: iret
ex11_proc: iret
ex12_proc: iret
ex13_proc: iret
ex14_proc: iret
ex15_proc: iret
ex16_proc: iret

; BX = selector, AX = new limit
Set_Limit PROC
  push es
  push bx
  push Gdt_Alias
  pop es
  and bx, 0FFF8h
  mov es:[bx], ax
  pop bx
  pop es
  ret
Set_Limit ENDP

; AX = number, DS:DI = buffer for 4 hex digits
Hex_Word PROC
  mov cx, 4
Hex_1:
  rol ax, 4
  mov dl, al
  and dl, 0Fh
  cmp dl, 9
  jbe Hex_2
  add dl, 7
Hex_2:
  add dl, '0'
  mov [di], dl
  inc di
  loop Hex_1
  ret
Hex_Word ENDP

Gate_A20 PROC
  cli
  call Empty_8042
  jnz Gate_1
  mov al, 0D1h
  out Status_Port, al
  call Empty_8042
  jnz Gate_1
  mov al, ah
  out Port_A, al
  call Empty_8042
Gate_1:
  ret
Gate_A20 ENDP

Empty_8042 PROC
  push cx
  xor cx, cx
Empty_1:
  in al, Status_Port
  and al, 00000010b
  loopnz Empty_1
  pop cx
  ret
Empty_8042 ENDP

Form_32Bit_Address PROC
  shl edx, 4
  add edx, ecx
  mov ecx, edx
  shr ecx, 16
  ret
Form_32Bit_Address ENDP

Int10_Proc PROC near
  pusha
  xor cx, cx
  mov cl, dh
  sal cl, 1
  xor dh, dh
  imul dx, 160
  add dx, cx
  push Video_Desc
  pop es
  mov di, dx
m:
  mov ax, [bx]
  cmp al, '$'
  jz ex
  mov cx, es:[di]
  mov ah, ch
  stosw
  inc bx
  jmp short m
ex:
  popa
  iret
Int10_Proc ENDP

My_Proc PROC
  pusha
  push es
  push Video_Desc
  pop es
  mov dh, 0Fh
  call Paint_Screen
  mov ax, Cs_Data
  mov ds, ax
  lea bx, Mess
  mov dx, 200Bh
  int 39
  pop es
  popa
  ret
My_Proc ENDP

Paint_Screen PROC
  push cx
  push si
  push di
  push es
  mov cx, 80*25
  xor si, si
  xor di, di
Paint1:
  lodsw
  mov ah, dh
  mov al, 20h
  stosw
  loop Paint1
  pop es
  pop di
  pop si
  pop cx
  ret
Paint_Screen ENDP

Cseg_Leng EQU $
Cseg ENDS
END Start
