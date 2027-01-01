---
cells: ["`function-concatenate`", "`FUNCTION CONCATENATE`: the arguments one after another", "GnuCOBOL", "flagged", "`FUNCTION CONCAT` (§2023:15.18, COBOL-2023)"]
---
**The function is `FUNCTION CONCAT` of COBOL-2023 at every edition, and takes a single argument too**, whose value is then the function's value. The arguments are those of `CONCAT`: alphanumeric or national, or an unsigned integer of usage
DISPLAY. A signed item or one with decimal places is refused (COBOL1627), as `CONCAT` refuses it; GnuCOBOL joins its storage characters, a sign that is punched into the last digit included.

- **The functions of GnuCOBOL need no declaration.** This holds for all six rows `function-…` of this section: the word `FUNCTION` and the name are enough, with no `REPOSITORY` paragraph. A program whose repository has `FUNCTION ALL INTRINSIC`
  or names the function may leave out the word `FUNCTION`, as for the standard's functions.
- **A name of the program's own wins.** None of the names is reserved. A data item, a paragraph or any other declaration by the name is what the name means, and a user-defined function that the repository names
  (`FUNCTION CONCATENATE.`) is the function that `FUNCTION CONCATENATE` calls.
