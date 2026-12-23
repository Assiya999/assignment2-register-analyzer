section .data
;1. Part A. General-Purpose Registers
value_a     dq 100
value_b     dq 250
value_c     dq 500
byte_data   db 0x3A
word_data   dw 0x1234
;2. Part B: Array for Addressing Modes
numbers     dq 10, 20, 30, 40, 50
;4. Bitwise Operations
bit_a       db 0x3C
bit_b       db 0x0F

section .bss
; Storage for memory addressing results
indirect_res    resq 1
based_idx_res   resq 1
elem1_res       resq 1
elem2_res       resq 1
elem4_res       resq 1
; Storage for bitwise operation results
and_res         resb 1
or_res          resb 1
xor_res         resb 1
not_res         resb 1

section .text
global main 
main:
    mov rbp, rsp; for correct debugging

;1. Part A. Task 1: Register Assignment
mov rax, [value_a]          
mov rbx, [value_b]          
mov rcx, [value_c]          
mov al, [byte_data]         
mov dx, [word_data]  
       
;1. Part A. Task 2:; Experiment with RAX / EAX / AX / AH / AL
mov rax, 0x123456789ABCDEF0 ; Load full 64-bit value
mov al, 0x55                ; Modify AL -> low byte becomes 0x55
mov ax, 0x1122              ; Modify AX -> low 16 bits become 0x1122
mov eax, 0xAABBCCDD         ; Modify EAX -> low 32 bits = 0xAABBCCDD, high 32 zeroed
 

;2. Part A. Register and Immediate Addressing
mov rax, rbx
mov rcx, 100
mov rdx, 0x1234


;2. Part B. 
;Task 1: Direct Memory Addressing
mov rax, [numbers] ;10

;Task 2: Register indirect addressing
lea rbx, [numbers]
mov rdx, [rbx]
mov [indirect_res], rdx

;Task 3: Based-indexed addressing [base + index*scale]
lea rbx, [numbers]
mov rcx, 2                  ; Index 2 -> third element (30)
mov rax, [rbx + rcx*8]
mov [based_idx_res], rax
    
; Task 4: Displacement and indexed addressing

; Second element: numbers[1] (offset = 1 * 8 = 8) -> 20
mov rax, [numbers + 8]
mov [elem1_res], rax

; Third element: numbers[2] (index = 2, scale = 8) -> 30
mov rcx, 2
mov rax, [numbers + rcx*8]
mov [elem2_res], rax

; Fifth element: numbers[4] (index = 4, scale = 8, disp = 0) -> 50
mov rcx, 4
mov rax, [numbers + rcx*8]
mov [elem4_res], rax



;3. Processor Flags (ZF, CF, SF, OF)

;Part A. Zero Flag (ZF) (25 - 25 = 0 -> ZF=1, CF=0, SF=0, OF=0)
mov rax, 25
sub rax, 25

; Part B & C: Carry Flag & Sign Flag (3 - 5 = 0xFFFE in 16-bit -> CF=1, SF=1)
mov ax, 3
sub ax, 5

; Part D: Overflow Flag (127 + 1 = 0x80 in 8-bit signed -> OF=1, SF=1, CF=0)
mov al, 127
add al, 1



;4. Bitwise Operations

; Part A: AND
mov al, [bit_a]
and al, [bit_b]
mov [and_res], al

; Part B: OR
mov al, [bit_a]
or al, [bit_b]
mov [or_res], al

; Part C: XOR
mov al, [bit_a]
xor al, [bit_b]
mov [xor_res], al

;Part D: NOT
mov al, [bit_a]
not al
mov [not_res], al

    xor rax, rax
    ret
