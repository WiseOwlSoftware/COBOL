**What the mode does not accept.** These forms stay errors, because they hide a mistake or have no meaning a reader could rely on:

- A literal with no closing quotation mark.
- A missing period that would change which statements a paragraph or a sentence holds, such as the one after the program-name.
- An arithmetic or boolean expression as an argument of a CALL that names no program-prototype, and a numeric literal with a fraction or
  beyond 32 bits. GnuCOBOL refuses the expression and passes other digits than the program wrote for the literal.
- BY VALUE before a nonnumeric literal, an alphanumeric item or a group.
- A table of level 01 that the procedure division header names. GnuCOBOL refuses it too.
- A record of a file that is a table. In GnuCOBOL the record has the size of one element, so READ leaves the others without
  data, and WRITE of it is refused.
- A FILE STATUS item in a table. GnuCOBOL stores the status in the first element.
- `PERFORM procedure-name ... END-PERFORM`. GnuCOBOL refuses it too.
- One word for a data item and a condition-name, a paragraph or a section. GnuCOBOL refuses the reference too.
- A numeric VALUE literal that does not fit its item.
- UNSTRING INTO a binary, packed-decimal or edited item. GnuCOBOL reads a sign and a decimal point in the characters it moves there, and
  MOVE of an alphanumeric item does not here, so the same text would give another number.
- EXIT SECTION in a program without sections. In GnuCOBOL it ends the program.
- A STRING or UNSTRING pointer too small to hold the length of the item plus 1. It loses its value.
- An index-name as a receiving operand of MOVE, ADD or ACCEPT. Write SET.

**Differences from GnuCOBOL.**

- `COMPUTE N = A+1` means A plus 1. GnuCOBOL reads `+1` as a signed literal and refuses the statement.
- A key of `USAGE COMP-5`, `COMP-1` or `COMP-2` is stored with its most significant byte first, so keys of zero and above are in the order of their
  values. GnuCOBOL orders such a key by the bytes of the processor.
- An integer literal passed to a program is a 32-bit binary integer in both, with the most significant byte first here (Annex A.1 item 205). A
  parameter described `PIC S9(9) COMP-5` or `BINARY-LONG` receives the same value.
- A figurative constant passed to a program is one character, or the literal of ALL once, with spaces after it to the end of the parameter. GnuCOBOL
  passes the same characters, and what follows them in storage is not defined.
- A literal passed to a program is passed again as it is written by the next CALL, whatever the called program stored in it.
