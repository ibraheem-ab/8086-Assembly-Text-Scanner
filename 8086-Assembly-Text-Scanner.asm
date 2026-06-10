.model small

;Stack Segment  
.stack 64

;==============================(Data Segment)==============================      

.data
block label byte    


maxLen db 250
actLen db ?
txt db 250 dup(' ')

block2 label byte
result db 6 dup(?)  


sum dw ?
col db 38
row db 12 

;==============================(Code Segment)============================== 

.code  
main proc far
    mov ax, @data
    mov ds, ax 

    call enterTxt
    cmp actLen,0
    je stopProg

    call clearScrn
    call scanTxt
    call moveArrows

stopProg:
    mov ax,4C00h
    int 21h 
    
main endp

;==========================================================================
;==========================================================================
 
clearScrn proc near
    mov ax,0600h
    mov bh,71h
    mov cx,0000h
    mov dx,184Fh
    int 10h
    ret
clearScrn endp

;==========================================================================
;========================================================================== 

enterTxt proc near
    mov ah,0Ah
    lea dx,block
    int 21h
    ret
enterTxt endp

;==========================================================================
;==========================================================================

scanTxt proc near
    lea si,txt       
    xor dx,dx       
    mov cl,actLen     
    mov ch,0
    mov bl,0        

scaNxt:
    mov al,[si]       
    cmp al,'-'        
    jne scanDig     

    
    mov bl,1          
    inc si           
    dec cl            
    mov al,[si]      

    cmp al,'0'       
    jb clearFlag     
    cmp al,'9'      
    ja clearFlag       
    jmp scanDig      

clearFlag:
    mov bl,0        

scanDig:
    cmp al,'0'        
    jb skipChar
    cmp al,'9'        
    ja skipChar

    sub al,'0'        
    mov ah, 0

    cmp bl,1          
    jne addToSum      
    neg ax            
    mov bl,0         

addToSum:
    add dx,ax        

skipChar:
    inc si             
    loop scaNxt       

    mov sum,dx       
    call print       

    ret
scanTxt endp

;==========================================================================
;==========================================================================
print proc near
    push ax
    push bx
    push cx
    push dx
    push si
    push di

    mov ax,sum
    mov si,offset result + 6 
    mov cx,0                
    mov di,0               

    cmp ax,0
    jne check_sign

    dec si
    mov [si],'0'
    inc cx
    jmp set_cursor

check_sign:
    cmp ax,0
    jge convert_digits
    neg ax
    mov di,1

convert_digits:
convert_loop:
    xor dx,dx
    mov bx,10
    div bx
    add dl,'0'
    dec si
    mov [si],dl
    inc cx
    cmp ax,0
    jne convert_loop

    cmp di,1
    jne set_cursor
    dec si
    mov [si],'-'
    inc cx

set_cursor:
    mov dl,col         
    mov dh,row
    mov ah,02h
    mov bh,0
    int 10h

    mov bx,cx
print_loop:
    mov dl,[si]
    mov ah,02h
    int 21h
    inc si
    dec bx
    jnz print_loop

    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
print endp

;==========================================================================
;==========================================================================

moveArrows proc near
arrow:
    mov ah,00h
    int 16h
    cmp al,13
    je stopExe

    cmp ah,48h 
    je up 
    
    cmp ah,4Dh
    je right 
    
    cmp ah,50h
    je down
    
    cmp ah,4Bh
    je left

    jmp arrow

up:
    mov row,0
    mov col,38
    jmp redraw

right:
    mov row,12
    mov col,77
    jmp redraw    

down:
    mov row,23
    mov col,38
    jmp redraw

left:
    mov row,12
    mov col,0
    jmp redraw

redraw:
    call clearScrn
    call print
    jmp arrow

stopExe:
    ret
moveArrows endp