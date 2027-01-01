---
cells: ["`function-hex`", "`FUNCTION HEX-OF`, `FUNCTION HEX-TO-CHAR`: the hexadecimal digits of an argument's storage, and the characters that digits stand for", "GnuCOBOL", "flagged", "`FUNCTION CONVERT (argument ANY ANUM HEX)` and `FUNCTION CONVERT (argument HEX ANUM)` (§2023:15.19, COBOL-2023)"]
---
**`HEX-OF` gives two digits, `0` to `9` and `A` to `F`, for each byte its argument occupies**, in storage order: `HEX-OF ("AB")` is `4142`, and of a `PIC S9(4) BINARY` item that holds 258 it is `0102`. The bytes are those that the item has in this
implementation (section 7, Annex A.1 items 205 to 210), so a program that prints them for a binary, packed or signed item prints what the item's representation here is.

**`HEX-TO-CHAR` is the other direction**: `HEX-TO-CHAR ("4142")` is `AB`. Digits in small letters are accepted. An argument that is not an even number of hexadecimal digits is an argument error, as for `CONVERT`.

The rule on declarations and on names of the program's own is that of `function-concatenate`.
