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
      [24.03.2026],
      [Н.И. Синёв],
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
  #text[Вычисление для знаковых целых чисел]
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
      [24.03.2026],
      [Д.Л. Чернов ],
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

Согласно варианту №83, необходимо вычислить значение функции для знаковых 64-битных чисел:

$W = (7A^2 - 4B^2) / 9$

Требования к программе:

Поддержка консольного ввода переменных $A, B$.

Вывод результата (частное и остаток) на консоль.

Использование знаковых инструкций.

= Формализация

Реализация выполнена на языке ассемблера GAS для архитектуры x86_64 в ОС Linux.

Тип данных: используются 64-битные регистры и формат `%ld`.

Так как в лабораторной работе используются знаковые переменные, для вычислений применяются знаковые арифметические инструкции.

Алгоритм:
ввод данных через `scanf`, вычисление квадратов через `imul`, деление через `idiv` с предварительным знаковым расширением регистра `rax` в пару `rdx:rax` командой `cqo`.

Ссылка на репозиторий: #link("https://github.com/whitetears2/lr83")

= Исходный код программы
```asm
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
```

= Тестирование

== Ручное тестирование

Набор 1: $A=5, B=2$. Результат: $17$ (ост. 6)

Набор 2: $A=3, B=3$. Результат: $3$ (ост. 0)

== Результаты работы программы
Ниже представлены результаты программного тестирования.

#figure(
table(
columns: 4,
align: center + horizon,
table.hline(),
[Тест], [A], [B], [Ожидаемый результат],
table.hline(),
[1], [3], [3], [3, ост 0],
[2], [4], [1], [12, ост 0],
[3], [2], [5], [-8, ост 0],
table.hline(),
),
caption: [Сводная таблица тестов],
)


#figure(
image("screen2.png", width: 80%),
caption: [Скриншот выполнения программы],
)

= Выводы

В ходе лабораторной работы была изучена работа со знаковыми целыми числами в архитектуре x86_64 и синтаксисе GAS. Была разработана программа для вычисления выражения $W = (7A^2 - 4B^2) / 9$ с использованием знаковых инструкций `imul` и `idiv`.

Программа успешно выполняет ввод исходных данных, вычисляет значение выражения и выводит частное и остаток от деления. Результаты тестирования совпадают с ручными вычислениями. Лабораторная работа выполнена верно.