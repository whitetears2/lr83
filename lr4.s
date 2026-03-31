# Вариант 18
# Переписать из массива A в массив B те элементы массива A,
# индексы которых являются полными квадратами (1, 4, 9, 16, 25, ...)

.section .rodata
msg_a:    .string "Array A: "
msg_b:    .string "\nArray B: "
fmt_out:  .string "%ld "
newline:  .string "\n"

.section .data
# Массив A из 25 элементов
A:
    .quad 12, 7, 19, 25, 31
    .quad 4, 18, 9, 27, 33
    .quad 15, 6, 21, 8, 42
    .quad 11, 14, 5, 30, 17
    .quad 28, 13, 16, 20, 99

# Массив B на 25 элементов
B:
    .quad 0, 0, 0, 0, 0
    .quad 0, 0, 0, 0, 0
    .quad 0, 0, 0, 0, 0
    .quad 0, 0, 0, 0, 0
    .quad 0, 0, 0, 0, 0

.section .text
.globl main
.extern printf

main:
    push %rbp
    mov %rsp, %rbp
    sub $32, %rsp              # стек выровнен

    # [rbp-8]  = i
    # [rbp-16] = k
    # [rbp-24] = j

    # --- Вывод массива A ---
    mov $msg_a, %rdi
    xor %eax, %eax
    call printf

    movq $0, -8(%rbp)         # i = 0

print_a:
    mov -8(%rbp), %rax
    cmp $25, %rax
    jge print_a_done

    mov -8(%rbp), %rax
    imul $8, %rax, %rax
    lea A(%rip), %rdx
    add %rax, %rdx
    mov (%rdx), %rsi

    mov $fmt_out, %rdi
    xor %eax, %eax
    call printf

    incq -8(%rbp)
    jmp print_a

print_a_done:
    mov $msg_b, %rdi
    xor %eax, %eax
    call printf

    movq $0, -16(%rbp)        # k = 0
    movq $1, -24(%rbp)        # j = 1

copy_loop:
    # idx = j*j
    mov -24(%rbp), %rax
    imul %rax, %rax           # rax = j^2

    # если idx > 25, конец
    cmp $25, %rax
    jg copy_done

    # взять A[idx] при нумерации с 1
    mov %rax, %rcx
    dec %rcx
    imul $8, %rcx, %rcx

    lea A(%rip), %r8
    add %rcx, %r8
    mov (%r8), %r9            # r9 = A[idx]

    # B[k] = A[idx]
    mov -16(%rbp), %rdx
    imul $8, %rdx, %rdx
    lea B(%rip), %r10
    add %rdx, %r10
    mov %r9, (%r10)

    # вывести элемент B
    mov %r9, %rsi
    mov $fmt_out, %rdi
    xor %eax, %eax
    call printf

    incq -16(%rbp)            # k++
    incq -24(%rbp)            # j++
    jmp copy_loop

copy_done:
    mov $newline, %rdi
    xor %eax, %eax
    call printf

    leave
    xor %eax, %eax
    ret

.section .note.GNU-stack,"",@progbits
