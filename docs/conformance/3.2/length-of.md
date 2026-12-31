---
cells: ["`length-of`", "`LENGTH OF identifier`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "`FUNCTION BYTE-LENGTH (identifier)` (§2023:15.14.2; COBOL-2002 and later)"]
---
**The value is the number of bytes identifier occupies**, an unsigned integer, written wherever a sending integer operand is: in an arithmetic expression, a condition, a `MOVE`, a `DISPLAY`, a subscript, a reference modifier. It is
`FUNCTION BYTE-LENGTH`'s value, not `FUNCTION LENGTH`'s: `LENGTH OF` a `PIC N(4)` item is 8. A reference modifier is measured (`LENGTH OF X(3:4)` is 4) and a group with an `OCCURS … DEPENDING ON` table has the length it has when the statement
runs. The element of a table is measured without a subscript as well (`LENGTH OF ELEMENT`), as one element, where every occurrence has one length.

- **What it takes.** A data item of any class, an index data item and a pointer among them (eight bytes each), a reference-modified item, a function-identifier. The content of the item is not read. An
  index-name is no data item and is refused (COBOL1637).
- **As an argument.** `CALL … USING BY CONTENT LENGTH OF X` passes a four-byte binary integer, which the called program describes as `PIC S9(9) BINARY`, `COMP-5` or `BINARY-LONG`. The phrase `BY CONTENT` is needed: the
  length is a value and no item of a section (COBOL1677). In a `CALL` that names a prototype the value is converted to the formal parameter, as any expression is.
- **The word.** `LENGTH` is reserved in every edition and no standard statement writes it before `OF`, so no conforming program changes. A program that frees the word with `>>COBOL-WORDS` has a user-defined word, and
  `LENGTH OF GROUP-1` is then the qualified reference it always was. `01 K CONSTANT AS LENGTH OF X` is the standard's own (§2023:13.10.2) and is not flagged; it counts character positions.
