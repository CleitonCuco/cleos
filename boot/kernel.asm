[bits 32]
[org 0x10000] 


start:
    mov byte [0xb8002],'k'
    mov byte [0xb8003],0x0f
    
    .hang:
        hlt
        jmp .hang


times 512 - ($-$$) db 0

