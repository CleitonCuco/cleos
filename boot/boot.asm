[org 0x7c00]
[bits 16]

STAGE2_SECTORS equ 4

start:
  xor ax,ax
  mov ds,ax
  mov ss,ax
  mov es,ax
  mov sp,0x7c00
  cld

  mov [boot_drive],dl

  mov si,msg_boot
  call print_string

  mov ah,0x02
  mov al,STAGE2_SECTORS
  mov ch,0
  mov cl,2
  mov dh,0
  mov dl,[boot_drive]
  mov bx,0x7e00
  int 0x13
  jc disk_error
  cmp al,STAGE2_SECTORS
  jne disk_error

  jmp stage2

disk_error:
  mov si,msg_error
  call print_string
.hang:
  hlt
  jmp .hang

print_string:
  lodsb
  or al,al
  jz .done
  mov ah,0x0e
  mov bh,0
  int 0x10
  jmp print_string
.done:
  ret

boot_drive db 0
msg_boot   db 'boot ok, loading stage 2...',13,10,0
msg_error  db 'disk error',0

times 510 - ($-$$) db 0
dw 0xaa55

stage2:
  mov si,msg_stage2
  call print_string
  
  mov ax,0x1000
  mov es,ax
  xor bx,bx

  mov ah,0x02
  mov al,1 
  mov ch,0
  mov cl,STAGE2_SECTORS+2 
  mov dh,0 
  mov dl,[boot_drive]
  int 0x13
  jnc .ok
  jmp disk_error

  .ok:
     jmp enter_protected_mode




;setting the entries
gdt_start:
    dq 0x0000000000000000 ; the null segment

gdt_code:
    dw 0xffff      ;  limit 
    dw 0x0000      ;  base 
    db 0x00        ;  base  
    db 10011010b   ;  access byte
    db 11001111b   ;  flags + limit "4 bits each"
    db 0x00        ;  base

gdt_data:
    dw 0xffff      ;  limit
    dw 0x0000      ;  base
    db 0x00        ;  base
    db 10010010b   ; access byte
    db 11001111b   ; flags + limit
    db 0x00        ; base

gdt_end:

code_seg equ gdt_code - gdt_start
data_seg equ gdt_data - gdt_start
    

gdt_descriptor:
    dw gdt_end -gdt_start -1
    dd gdt_start

enter_protected_mode:
  cli
  call enable_a20line
  lgdt [gdt_descriptor]

  ;enabling the PE bit ... 
  mov eax,cr0
  or  eax,1
  mov cr0,eax

;far jump
jmp code_seg:protected_mode

;enabling the a20 line
enable_a20line:
   in  al,0x92
   or al,2 
   and al,0xfe
   out 0x92,al 
   ret



[bits 32]
protected_mode:
   mov ax,data_seg
   mov ds,ax
   mov es,ax
   mov fs,ax
   mov gs,ax
   mov ss,ax
   mov esp,0x90000

   ;0xB8000 <- here starts the video memory
   mov byte [0xb8000], 'x'
   mov byte [0xb8001], 0x0f
   
   jmp 0x10000



msg_stage2 db 'by seeing this it means the stage 2 loading attempt did not suck much',0

times (STAGE2_SECTORS*512) - ($ - stage2) db 0
