---
cells: ["`level-78-constant`", "a level-number 78 entry, `78 name [IS GLOBAL] VALUE [IS] value`, at every edition: *name* is a constant-name. *value* is a literal, a figurative constant, an arithmetic expression of literals and constant-names, or the length of an item", "Micro Focus, GnuCOBOL", "flagged", "`01 name CONSTANT AS value` (§2023:13.10; none in COBOL-85)"]
---
**A level-number 78 entry is the constant entry under another spelling**, and the name may stand wherever a constant-name
may. It differs from the constant entry where Micro Focus and GnuCOBOL do:

- It stands anywhere among the entries of a section. Between the entries of a record it does not end the record, as the
  standard's constant entry does.
- An expression is evaluated from left to right with no precedence among the operators, and each quotient is cut to an
  integer: `5 + 2 * 3` is 21. Parentheses group. The constant entry follows §2023:7.3.6, where the same expression is 11.
- *value* may be a figurative constant, `ALL "text"` included. The name is then that figurative constant wherever it stands:
  a MOVE, a VALUE clause and a comparison repeat it to the size of the other operand, `ZERO` is the number 0 where a number is
  asked for, and a position that admits no figurative constant (the literal of ASSIGN, an operand that shall not begin with
  ALL) refuses the name. The constant entry admits no figurative constant (§2023:13.10.3 SR6), and refuses one.

`NEXT` and `START OF` as the value, and a list of literals, are not accepted.
