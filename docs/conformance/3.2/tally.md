---
cells: ["`tally`", "The special register `TALLY`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "a data item: `01 TALLY GLOBAL PIC 9(5) BINARY VALUE ZERO.` (§2023:13.16)"]
---
**`TALLY` is the item that the entry `01 TALLY GLOBAL PIC 9(5) BINARY VALUE ZERO.` would describe**, in an outermost program that refers to `TALLY`, or contains a program that does, with no declaration of it. It takes any place such an item does: the count of `INSPECT … TALLYING`, an operand of `ADD`, a
subscript, the index of `PERFORM … VARYING`.

- **Whose it is.** One outermost program and the programs it contains have one `TALLY`; a separately compiled program, and another outermost program of the same source file, has its own. It is 0 when the program is first entered, and again after a `CANCEL`; it keeps its
  value from one `CALL` to the next. No statement sets it back to 0, `INSPECT` included.
- **A name of the program's own wins.** `TALLY` is not reserved. In a program that declares the name as anything at all, a data item, a paragraph, a mnemonic-name, it is that name; a reference anywhere,
  `OCCURS … DEPENDING ON TALLY` too, declares nothing. The register is a record of the outermost program, so when that program itself declares the name, the programs it contains have no register either.
- **Where it is not.** In a method: declare the count there.
