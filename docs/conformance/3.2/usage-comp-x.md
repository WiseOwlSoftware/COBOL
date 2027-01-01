---
cells: ["`usage-comp-x`", "`USAGE COMP-X` / `COMPUTATIONAL-X`: a binary number without a sign of as many bytes as the PICTURE says", "Micro Focus, GnuCOBOL", "flagged", "`BINARY-CHAR UNSIGNED`, `BINARY-SHORT UNSIGNED`, `BINARY-LONG UNSIGNED`, `BINARY-DOUBLE UNSIGNED` (§2023:13.18.60.4 GR12), with no PICTURE clause"]
---
**With `PIC X(n)` the item is a number of n bytes that uses the whole range of the bytes**, for n of 1, 2, 4 and 8: `PIC X COMP-X` holds 0 to 255. It is the item that the standard form describes, high-order byte first, and every statement takes it as it takes
that one.

**With a numeric PICTURE the item is `USAGE BINARY`**, and holds the values the PICTURE describes, for the PICTUREs whose bytes are the same in both: 1 to 4 digits, 8 and 9, 17 and 18.

- **What is refused** (COBOL0881). An entry with no PICTURE clause, which says no size; and a PICTURE that describes 3, 5, 6 or 7 bytes, or more than 8, `PIC X(3) COMP-X` and `PIC 9(6) COMP-X` for example. Micro Focus and GnuCOBOL have such items, and
  a record with one keeps its layout there; here no usage has such a size, and to give the item another would move every item after it. Describe such bytes as `PIC X(3)` and compute the value.
- **DISPLAY** of the item shows all the digits its bytes can hold, so three for `PIC X COMP-X`; GnuCOBOL shows two for it.
- **A MOVE to an alphanumeric item** is refused where the standard refuses it for the standard form: a `BINARY-CHAR` item is no operand of it (COBOL0819, §2023:14.9.25.3 SR8).
- **The words are not reserved.** `COMP-X` is the usage only where a usage is written and the program names nothing with the word. After an index-name of an INDEXED BY phrase it is the next index-name, as the standard has it (§2023:13.18.38.2);
  where nothing refers to that index, a warning says so (COBOL9853).
