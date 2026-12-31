---
cells: ["`listing-control-line`", "a line that holds `EJECT`, `SKIP1`, `SKIP2`, `SKIP3` or `TITLE literal` and nothing else, with or without a period; it acts on the source listing. No word is reserved", "IBM Enterprise COBOL, Micro Focus", "flagged", "the PAGE and LISTING directives (§2023:7.3.19, §2023:7.3.18); a `/` comment line in COBOL-85"]
---
**The line acts on the listing and is not printed.** `EJECT` starts a page, `SKIP1` to `SKIP3` put that many blank rows
before the next line, and `TITLE` starts a page and prints the literal in the heading of that page and of those after it.
A line the listing leaves out (LISTING OFF, `COPY ... SUPPRESS`) does nothing.

**A program's own word stays its own.** After a separator period the line is a control line unless the word begins a
paragraph or section header. Inside a statement or an entry it is one only when the program writes the word nowhere else, and no paragraph header
`EJECT.` of the same Procedure Division and no INDEXED BY list declares it.
`EJECT.` with a period before a statement is the header of a paragraph named EJECT, which ends the paragraph before it;
it is read so, with the warning COBOL9843. In the comment-entry of an IDENTIFICATION DIVISION paragraph the words are
part of the comment.
