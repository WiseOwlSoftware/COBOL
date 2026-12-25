*>--- conformance-case
*> id: g2002-free-continued-line-without-content
*> rules: [2002-SR-6.3.1-p2, 2014-SR-6.4.1-p2, SR-6.4.2-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: g2002-free-continued-line-with-content
*> source-format: free
*>---
*> §2002:6.3.1 p2 - "At least one alphanumeric character, national character, or hexadecimal digit of
*> the literal content shall be specified on the continued line and on each continuation line": the
*> continued line, the one of the entry's level-number, has none.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRCNTL.
DATA DIVISION.
WORKING-STORAGE SECTION.
*> <<
01 Y PIC X(4) VALUE ""-
    "ABCD".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY Y
    STOP RUN.
