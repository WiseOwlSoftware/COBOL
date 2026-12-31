---
cells: ["`return-code`", "The special register `RETURN-CODE`", "IBM Enterprise COBOL, Micro Focus, GnuCOBOL", "flagged", "`STOP RUN WITH NORMAL STATUS value` for the exit status (§2023:14.9.42.2, COBOL-2002 and later); the `RETURNING` item of a `CALL` for a value a called program gives its caller (§2023:14.9.4.2, COBOL-2002 and later)"]
---
**`RETURN-CODE` is a `PIC S9(9) COMP-5` item of the run unit, and it is the run unit's exit status** (one value, not two: §7 items 192 and 193). It is read and written wherever
an integer data item is, with no declaration. The name is not reserved: any declaration of the program with that name, of whatever type (a data item, a paragraph, a file, a mnemonic-name, a symbolic-character), is what
the name means in it and in the programs that inherit the declaration, and the register is found only by a reference that would otherwise be undefined (COBOL1639).

- **What it holds.** Every value of its four bytes, -2,147,483,648 to 2,147,483,647, as a `COMP-5` item does. Every statement takes it as it takes such an item: a `MOVE` to an
  alphanumeric or group item, to a numeric or numeric-edited item, a relation with a number. A `MOVE` to an alphanumeric item gives nine digits without the sign, so the last nine of a longer value.
  What is refused for a `COMP-5` item is refused for it: an operand of `STRING` (COBOL1626) and a comparison with an alphanumeric operand (COBOL2532).
- **What a program starts with.** 0. A program that a `CALL` activates starts with 0 too, each time; a program contained in another shares the register of the
  outermost program that contains it and finds what that program left there.
- **What a CALL leaves in it.** The value the called program left, 0 when it left none. A `CALL` with a `RETURNING` phrase has its result in that item and leaves the
  caller's register as it was, as does the reference of a user-defined function and a `CALL` that finds no program.
- **What ends the run unit with it.** `STOP RUN` and the main program's `GOBACK`, or the end of its procedure division, return the register as the exit code. A statement that gives a value of
  its own (`STATUS`, `ERROR`, `NORMAL`, and the extensions `stop-run-value` and `goback-returning`) returns that. `GOBACK RETURNING value` and `EXIT PROGRAM RETURNING value` store their value in the register, so the
  caller of a called program finds it there. When records were lost at the end of the run unit, a register of 0 is no status and the exit code is 1 (item 193).
- **What it is not.** It is no item of a section, so it cannot be a `CALL … USING` argument (COBOL1677) and has no address; move it to a data item.

Where the vendors differ: IBM describes the register as `PIC S9(4) BINARY`, GnuCOBOL and Micro Focus as `PIC S9(9) COMP-5`, which is the description here: it holds what either does and is the size of the
host's exit code. In GnuCOBOL a called program that is entered again finds the value it left the time before; here it starts with 0, which is what a caller that tests the register after each `CALL` needs, and
what a program entered for the first time finds in both. `DISPLAY RETURN-CODE` shows a sign and ten digits, as `DISPLAY` of any `COMP-5` item of four bytes does; GnuCOBOL shows ten for such an item
and nine for the register.
