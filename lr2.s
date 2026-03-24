# №83 - W = (7*A^2 - 4*B^2) / 9
# Для знаковых чисел

.section .rodata
prompt_a:   .string "Enter A: "
prompt_b:   .string "Enter B: "
fmt_in:     .string "%ld"
fmt_out:    .string "Result W = %ld, Remainder = %ld\n"

.section .text
.globl main
.extern printf
.extern scanf

main:
    push %rbp
    mov %rsp, %rbp
    sub $16, %rsp              # место на стеке для A и B, стек выровнен

    # --- Ввод A ---
    mov $prompt_a, %rdi
    xor %eax, %eax
    call printf

    mov $fmt_in, %rdi
    lea -8(%rbp), %rsi         # A
    xor %eax, %eax
    call scanf

    # --- Ввод B ---
    mov $prompt_b, %rdi
    xor %eax, %eax
    call printf

    mov $fmt_in, %rdi
    lea -16(%rbp), %rsi        # B
    xor %eax, %eax
    call scanf

    # Загружаем значения
    mov -8(%rbp), %r8          # r8 = A
    mov -16(%rbp), %r9         # r9 = B

    # 1. Считаем 7 * A^2
    mov %r8, %rax
    imul %r8                   # rax = A^2
    mov $7, %rcx
    imul %rcx                  # rax = 7*A^2
    mov %rax, %r10             # r10 = 7*A^2

    # 2. Считаем 4 * B^2
    mov %r9, %rax
    imul %r9                   # rax = B^2
    mov $4, %rcx
    imul %rcx                  # rax = 4*B^2

    # 3. Числитель = 7*A^2 - 4*B^2
    sub %rax, %r10

    # 4. Деление на 9
    mov %r10, %rax
    cqo
    mov $9, %rcx
    idiv %rcx                  # rax = частное, rdx = остаток

    # --- Вывод ---
    mov $fmt_out, %rdi
    mov %rax, %rsi
    # %rdx уже содержит остаток
    xor %eax, %eax
    call printf

    leave
    xor %eax, %eax
    ret

.section .note.GNU-stack,"",@progbits
