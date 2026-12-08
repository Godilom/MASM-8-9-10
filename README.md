# MASM, лабораторные работы 8, 9, 10 (вариант 8)

| Лаба | Тема | Папка |
|---|---|---|
| 8 | Функции (процедуры), без C++ | [lab8](lab8) |
| 9 | Создание динамических библиотек (DLL) | [lab9](lab9) |
| 10 | Защищённый режим Intel x86 (TASM, DOSBox) | [lab10](lab10) |

В каждой папке: исходники `.asm`, листинги `.lst` и отчёт `.docx`.

## Лаба 8. Периметр прямоугольного треугольника

Два прямоугольных треугольника заданы катетами, нужно определить, у какого периметр больше.
Подпрограмма `perimeter` лежит в отдельном файле `perim.asm` (P = a + b + √(a² + b²), результат в ST(0)),
основная программа `lab8.asm` тоже на ассемблере, без C++.

Сборка: проект Visual Studio x86 с MASM, добавить в проект оба файла `perim.asm` и `lab8.asm`.
Катеты 5, 12 и 7, 9, код возврата **1** (больше у первого; 2 у второго, 0 если равны).

## Лаба 9. DLL с функцией DelBlanks

`DelBlanks(pStr, newLen)` равномерно удаляет пробелы между словами (после каждого слова по одному пробелу за проход,
последний пробел между словами не удаляется), пока длина строки не станет равна `newLen`.
Возвращает 1 (true), если длина достигнута, и 0 (false), если удалять больше нечего или строка изначально не длиннее `newLen`.
В методичке последняя фраза задания звучит как «при **не**успешном завершении результат равен true», это опечатка, сделано по смыслу.

* `delblanks.asm` + `delblanks.def` — библиотека `delblanks.dll`
* `lab9.asm` — демонстрация:
  * неявное связывание (`DelBlanks PROTO` + `includelib delblanks.lib`): `'mama   myla    ramu'`, Len = 15 → `'mama myla  ramu'`, результат 1;
  * явное связывание (`LoadLibraryA` + `GetProcAddress`): `'ya   lyublyu  assembler'`, Len = 19 → `'ya lyublyu assembler'`, результат 0.
* Код возврата: `res1*10 + res2` = **10**.

Сборка из командной строки (x86 Native Tools Command Prompt): `build.bat`.

Сборка в Visual Studio: одно решение, два проекта (оба x86, Build Customizations → masm):
1. Проект `delblanks`: Configuration Type = Dynamic Library (.dll), добавить `delblanks.asm`,
   Linker → Input → Module Definition File = `delblanks.def`.
2. Проект `lab9`: Application (.exe), добавить `lab9.asm`, Linker → General → Additional Library Directories = папка, где лежит `delblanks.lib`
   (обычно `$(SolutionDir)Debug`). `delblanks.dll` должна лежать рядом с `lab9.exe`.
   Project Dependencies: `lab9` зависит от `delblanks`.

## Лаба 10. Защищённый режим (вариант 8)

Программа Demo из методички, дополненная по варианту 8: в GDT добавлен дескриптор `Gdt_Alias`, описывающий саму GDT как сегмент данных.
Процедура `Set_Limit` (BX = селектор, AX = новый предел) через этот дескриптор меняет предел дескриптора видеопамяти `Video_Desc`
с 1000h на 0F9Fh (80·25·2 − 1). Старое и новое значение считываются командой `LSL`, после возврата в реальный режим выводятся функцией DOS `09h`.
Также предел дескриптора `Cs_Data` поставлен 0FFFFh, как и написано в комментарии методички (для возврата в реальный режим DS/SS нужен предел 64 КБ).

Сборка и запуск в DOSBox:
1. Положить `lab10.asm` в папку с TASM (`TASM.EXE`, `TLINK.EXE`), например `C:\TASM`.
2. В DOSBox:
   ```
   mount c c:\tasm
   c:
   tasm /l lab10.asm
   tlink /t lab10.obj
   lab10
   ```
   `tasm /l` даёт листинг `lab10.lst`, `tlink /t` собирает COM-файл.
3. На экране появится «Protected Mode», затем:
   ```
   Variant 8: limit of Video_Desc changed in protected mode
   Old limit (LSL): 1000h
   New limit (LSL): 0F9Fh
   ```

`TASM32.EXE` и `TLINK32.EXE` — 32-битные программы для Windows: в DOSBox они могут не запуститься, а `TLINK32` не делает COM-файлы.
Если в папке преподавателя «Tasm32» есть `TASM.EXE` и `TLINK.EXE`, в DOSBox используйте их.

`dosbox_result.png` — снимок проверочного запуска в DOSBox 0.74. TASM в облаке недоступен, поэтому для проверки
та же программа была переписана один в один под NASM; сам `lab10.asm` нужно один раз собрать TASM у себя.
