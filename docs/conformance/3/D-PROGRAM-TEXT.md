- **D-PROGRAM-TEXT — The text of the literals of one compilation group (§2023:4.5, §1985:I.1.7 — the limits of an implementation)**:
  ⚠ implementor-defined. The different literals of the programs, functions and classes compiled into one assembly hold at
  most **16 MB of text, about 8,300,000 characters**. A .NET assembly keeps the text constants of its instructions in one
  heap that an instruction addresses with 24 bits (ECMA-335 II.24.2.4, III.1.9), two bytes a character; the compiler
  keeps 64 KB of it for its own names. A literal written more than once counts once. **The text a figurative constant
  repeats does not count**: "the string of characters is repeated character by character until the size of the resultant
  string is greater than or equal to the number of character positions in the associated data item" (§2023:8.3.3.6.4
  GR2), and the generated program does that repetition when the text is longer than 1,024 characters, so `01 B PIC
  X(10000000) VALUE ALL "Q".` holds one character of text, as do the same constant in a group, a table, a condition-name,
  INITIALIZE, MOVE and a comparison. Past the limit every back end refuses the compilation group with `COBOL9740`, at
  every edition. The size of a data item has its own limit, D-ITEM-SIZE.
