section .data
    filename    db "count.txt", 0
    msg_visits  db "Visits: ", 0
    newline     db 13, 10, 0
    default_num db "0", 0
    err_open    db "Error opening file", 13, 10, 0
    err_read    db "Error reading file", 13, 10, 0
    err_write   db "Error writing file", 13, 10, 0

section .bss
    buffer      resb 16
    number_str  resb 16

section .text
    global _start

print_string:
    mov eax, 4
    mov ebx, 1
    int 0x80
    ret

str_to_int:
    xor eax, eax
    xor ecx, ecx
    mov cl, [esi]
    cmp cl, 0
    je .done
    cmp cl, 10
    je .done
    cmp cl, 13
    je .done
.convert:
    movzx ecx, byte [esi]
    cmp cl, 0
    je .done
    cmp cl, 10
    je .done
    cmp cl, 13
    je .done
    sub cl, '0'
    imul eax, 10
    add eax, ecx
    inc esi
    jmp .convert
.done:
    ret

int_to_str:
    push ebx
    push ecx
    push edx
    mov ecx, 10
    mov edi, number_str + 15
    mov byte [edi], 0
    dec edi
    mov ebx, eax
    cmp ebx, 0
    jne .convert_loop
    mov byte [edi], '0'
    dec edi
    jmp .reverse
.convert_loop:
    xor edx, edx
    mov eax, ebx
    div ecx
    mov ebx, eax
    add dl, '0'
    mov [edi], dl
    dec edi
    cmp ebx, 0
    jne .convert_loop
.reverse:
    inc edi
    mov esi, edi
    pop edx
    pop ecx
    pop ebx
    ret

_start:
    mov eax, 5
    mov ebx, filename
    mov ecx, 0
    int 0x80
    cmp eax, -1
    je .file_not_exist
    mov ebx, eax
    mov eax, 3
    mov ecx, buffer
    mov edx, 15
    int 0x80
    cmp eax, -1
    je .read_error
    mov ecx, buffer
    mov esi, ecx
    call str_to_int
    mov ebx, eax
    jmp .close_file
.file_not_exist:
    mov ebx, 0
    jmp .increment
.read_error:
    mov eax, 4
    mov ebx, 1
    mov ecx, err_read
    mov edx, 19
    int 0x80
    mov ebx, 0
.close_file:
    mov eax, 6
    int 0x80
.increment:
    inc ebx
    mov eax, ebx
    call int_to_str
    mov eax, 4
    mov ebx, 1
    mov ecx, msg_visits
    mov edx, 8
    int 0x80
    mov eax, 4
    mov ebx, 1
    mov ecx, number_str
    mov edx, 16
    int 0x80
    mov eax, 4
    mov ebx, 1
    mov ecx, newline
    mov edx, 2
    int 0x80
    mov eax, 8
    mov ebx, filename
    mov ecx, 0x42
    mov edx, 0x1A4
    int 0x80
    cmp eax, -1
    je .write_error
    mov ebx, eax
    mov esi, number_str
    xor ecx, ecx
.count_len:
    cmp byte [esi + ecx], 0
    je .write_len
    inc ecx
    jmp .count_len
.write_len:
    mov eax, 4
    mov edx, ecx
    mov ecx, number_str
    int 0x80
    cmp eax, -1
    je .write_error
    mov eax, 6
    int 0x80
    jmp .exit
.write_error:
    mov eax, 4
    mov ebx, 1
    mov ecx, err_write
    mov edx, 18
    int 0x80
.exit:
    mov eax, 1
    xor ebx, ebx
    int 0x80