---
cells: ["`block-contains-zero`", "`BLOCK CONTAINS 0`, with `RECORDS`, `CHARACTERS` or neither: the operating environment chooses the size of a block", "IBM Enterprise COBOL, GnuCOBOL", "flagged", "leave the BLOCK CONTAINS clause out (§2023:13.18.10)"]
---
**BLOCK CONTAINS 0 changes nothing of the file.** The standard's integers of the clause are nonzero (§2023:5.5 1)), so
the literal 0 alone, not one end of a range and not a constant-name, is the extension. No file of Wise Owl COBOL has
blocks, so the clause has the effect it has with any other size: none.
