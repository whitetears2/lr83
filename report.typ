#set page(
  paper: "a4",
  margin: (top: 2cm, bottom: 2cm, left: 3cm, right: 1cm),
  numbering: none
)

#set text(
  lang: "ru",
  font: "Times New Roman",
  size: 12pt
)

#align(center)[
  #upper[ГУАП]
  #v(0.5cm)
  #upper[КАФЕДРА № 14]
  #v(2cm)
]

#grid(
  columns: (2fr),
  align(left)[
    #upper[ОТЧЕТ]\
    #upper[ЗАЩИЩЕН С ОЦЕНКОЙ]\
    #upper[]\
    #upper[ПРЕПОДАВАТЕЛЬ]
  ],
  align(center)[
    #v(0.5cm)
    #grid(
      columns: (2fr, 1fr, 2fr),
      gutter: 0.3em,
      [Старший преподаватель],
      [17.03.2026],
      [Синёв Н.И.],
      line(length: 100%),
      line(length: 100%),
      line(length: 100%),
      [должность, уч. степень, звание],
      [подпись, дата],
      [инициалы, фамилия]
    )
  ]
)

#align(center)[
  #v(2cm)
  #upper[ОТЧЕТ О ЛАБОРАТОРНОЙ РАБОТЕ]
  #v(0.8cm)
  #text[Вычисление для беззнаковых целых чисел]
  #v(0.8cm)
  #text[по курсу:]
  #text[программирования на языках ассемблера]
  #v(4cm)
]

#grid(
  columns: (2fr),
  align(left)[
    #upper[РАБОТУ ВЫПОЛНИЛ]
  ],
  align(center)[
    #v(0.5cm)
    #grid(
      columns: (1fr, 1fr, 1fr, 1.5fr),
      gutter: 0.3em,
      align(left)[#upper[СТУДЕНТ гр. №]],
      [1445],
      [17.03.2026],
      [Д.Л. Чернов],
      line(length: 0%),
      line(length: 100%),
      line(length: 100%),
      line(length: 100%),
      [],
      [],
      [подпись, дата],
      [инициалы, фамилия]
    )

    #v(4cm)

    Санкт-Петербург 2026
  ]
)

= Описание задания
Согласно варианту №83, необходимо вычислить значение функции для беззнаковых 64-битных чисел:

$X = (A^3 - B^3) / C^2$

Требования к программе:

Поддержка консольного ввода переменных $A, B, C$.

Вывод результата (частное и остаток) на консоль.

Использование только беззнаковых инструкций.

= Формализация
Реализация выполнена на языке ассемблера GAS для архитектуры x86_64 в ОС Linux.

Тип данных: используются 64-битные регистры и формат `%llu`.

Математическое ограничение: $A >= B$, $C != 0$.

Алгоритм:
ввод данных через `scanf`, вычисление степеней через `mulq`, деление через `divq` с предварительным обнулением регистра `rdx`.

Ссылка на репозиторий: #link("https://github.com/ТВОЙ_ЛОГИН/lab-asm-83")

= Исходный код программы
```asm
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
```
= Тестирование

== Ручное тестирование

Набор 1: $A=5, B=3, C=2$. Результат: $24$ (ост. 2)

Набор 2: $A=4, B=2, C=2$. Результат: $14$ (ост. 0)

== Результаты работы программы
Ниже представлены результаты программного тестирования.

#figure(
table(
columns: 5,
align: center + horizon,
table.hline(),
[Тест], [A], [B], [C], [Ожидаемый результат],
table.hline(),
[1], [10], [1], [3], [111, ост 0],
[2], [7], [6], [4], [7, ост 15],
[3], [6], [2], [2], [52, ост 0],
table.hline(),
),
caption: [Сводная таблица тестов],
)
#figure(
image("test1.png", width: 80%),
caption: [Скриншот выполнения программы],
)
= Выводы
В ходе лабораторной работы была изучена архитектура x86_64 и синтаксис GAS. Программа успешно вычисляет заданную функцию. Результаты тестов совпадают с расчетными. Лабораторная работа выполнена верно.