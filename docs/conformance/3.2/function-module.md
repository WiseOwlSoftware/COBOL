---
cells: ["`function-module`", "`FUNCTION MODULE-ID`, `MODULE-CALLER-ID`, `MODULE-SOURCE`, `MODULE-DATE`, `MODULE-TIME`, `MODULE-FORMATTED-DATE`: facts of the program that runs", "GnuCOBOL", "flagged", "`FUNCTION MODULE-NAME (CURRENT)`, `(NESTED)` and `(ACTIVATING)` (§2023:15.65, COBOL-2023) for the names; `FUNCTION WHEN-COMPILED` (§2023:15.99) for the date and time"]
---
The functions have no argument; an empty pair of parentheses may follow the name.

- **`MODULE-ID`** is the program-name of the program that the reference is in: in a contained program its own name, as `MODULE-NAME (NESTED)` gives it, and elsewhere what `MODULE-NAME (CURRENT)` gives.
- **`MODULE-CALLER-ID`** is the name of the program that called it. In a main program it is one space, because a function's value has at least one character; GnuCOBOL gives an empty value there.
- **`MODULE-DATE`** is the date of the compilation as eight digits, `20261231`, and **`MODULE-TIME`** its time as six, `094428`: the first eight characters and the next six of `FUNCTION WHEN-COMPILED`.
- **`MODULE-FORMATTED-DATE`** is both in the form `Dec 31 2026 09:44:28`. The day has two places, the first a space for a day below ten. The names of the months are English in every locale.
- **`MODULE-SOURCE`** is the name of the source file as the compiler was given it, also where a copybook has the reference. A path from the root of a file system is cut to the file's name, because its folders are those of the machine that compiled; a project build gives the compiler such a path.

`FUNCTION MODULE-PATH`, the place of the object program, is not here: an assembly can be loaded from memory and then has none. The rule on declarations and on names of the program's own is that of `function-concatenate`.
