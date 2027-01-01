---
cells: ["`function-stored-char-length`", "`FUNCTION STORED-CHAR-LENGTH`: the length of an argument without its trailing spaces", "GnuCOBOL", "flagged", "`FUNCTION LENGTH (FUNCTION TRIM (argument TRAILING))` (§2023:15.50, §2023:15.96; COBOL-2014 and later), except for an argument that is all spaces"]
---
**The value is the number of the last character of the argument that is not a space, and 0 when there is none**, an integer. It is written wherever `FUNCTION LENGTH` is, in a reference modifier for example:
`NAME (1:FUNCTION STORED-CHAR-LENGTH (NAME))`. The argument is an alphanumeric or national item, a literal or a group.

- **The one difference from the standard form.** `FUNCTION TRIM` of an argument that is all spaces has one character (or none, with `ZERO-LENGTH` in effect), so the standard form can give 1 where this function gives 0. A program that uses the value as the length of a
  reference modifier has to test for 0 first: a length of 0 raises EC-BOUND-REF-MOD.
- The rule on declarations and on names of the program's own is that of `function-concatenate`.
