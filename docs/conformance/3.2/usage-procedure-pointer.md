---
cells: ["`usage-procedure-pointer`", "`USAGE PROCEDURE-POINTER`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "`USAGE PROGRAM-POINTER` (§2023:13.18.60.4 GR24)"]
---
**The item is of `USAGE PROGRAM-POINTER`**: `SET P TO ENTRY "SUB"` stores the address of the program `SUB`, `CALL P` calls it, and it compares with `NULL` and with a program-pointer. What the vendors let such an item hold beside a program, the address of a
secondary entry point or of a C function, is not here, because the compiler has neither. The word is not reserved, as for `usage-comp-x`.
