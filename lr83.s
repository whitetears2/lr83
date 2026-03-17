# №83 - X = (A^3 - B^3) / C^2
# Для беззнаковых чисел
# Ограничения: A >= B, C != 0

.section .rodata
prompt_a:    .string "Enter A: "
prompt_b:    .string "Enter B: "
prompt_c:    .string "Enter C: "
fmt_in:      .string "%lu"
fmt_out:     .string "Result X = %lu, Remainder = %lu\n"
err_div0:    .string "Error: Division by zero!\n"
err_compare: .string "Error: for unsigned numbers A must be >= B!\n"

.section .text
.globl main
.extern printf
.extern scanf

main:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp              # место на стеке для A, B, C

    # --- Ввод A ---
    mov $prompt_a, %rdi
    xor %al, %al
    call printf

    mov $fmt_in, %rdi
    lea -8(%rbp), %rsi         # A
    xor %al, %al
    call scanf

    # --- Ввод B ---
    mov $prompt_b, %rdi
    xor %al, %al
    call printf

    mov $fmt_in, %rdi
    lea -16(%rbp), %rsi        # B
    xor %al, %al
    call scanf

    # --- Ввод C ---
    mov $prompt_c, %rdi
    xor %al, %al
    call printf

    mov $fmt_in, %rdi
    lea -24(%rbp), %rsi        # C
    xor %al, %al
    call scanf

    # Загружаем значения
    mov -8(%rbp), %r8          # r8 = A
    mov -16(%rbp), %r9         # r9 = B
    mov -24(%rbp), %r10        # r10 = C

    # Проверка C != 0
    test %r10, %r10
    jz division_error

    # Проверка A >= B для беззнаковых чисел
    cmp %r9, %r8
    jb compare_error

    # --- Вычисления ---

    # 1. Считаем A^3
    mov %r8, %rax              # rax = A
    mul %r8                    # rax = A^2
    mul %r8                    # rax = A^3
    mov %rax, %r11             # r11 = A^3

    # 2. Считаем B^3
    mov %r9, %rax              # rax = B
    mul %r9                    # rax = B^2
    mul %r9                    # rax = B^3

    # 3. Числитель = A^3 - B^3
    sub %rax, %r11             # r11 = числитель

    # 4. Знаменатель = C^2
    mov %r10, %rax             # rax = C
    mul %r10                   # rax = C^2
    mov %rax, %rcx             # rcx = знаменатель

    # Проверка знаменателя на ноль
    test %rcx, %rcx
    jz division_error

    # 5. Деление: rdx:rax / rcx
    mov %r11, %rax             # числитель в rax
    xor %rdx, %rdx             # обнуляем старшую часть
    div %rcx                   # rax = частное, rdx = остаток

    # --- Вывод ---
    mov $fmt_out, %rdi
    mov %rax, %rsi             # частное
    xor %al, %al
    call printf
    jmp exit_prog

division_error:
    mov $err_div0, %rdi
    xor %al, %al
    call printf
    jmp exit_prog

compare_error:
    mov $err_compare, %rdi
    xor %al, %al
    call printf

exit_prog:
    leave
    xor %eax, %eax
    ret

.section .note.GNU-stack,"",@progbits