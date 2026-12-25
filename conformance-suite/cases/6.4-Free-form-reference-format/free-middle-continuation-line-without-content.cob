*>--- conformance-case
*> id: free-middle-continuation-line-without-content
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2, 2002-SR-6.3.1-p2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free-middle-continuation-line-without-content-control
*> source-format: free
*>---
*> §2023:6.4.2 (§2014:6.4.1, §2002:6.3.1): "At least one alphanumeric character, national character,
*> or hexadecimal digit of the literal content shall be specified on the continued line and on each
*> continuation line." The literal stands on four lines. The continued line, the first continuation
*> line and the last one have content; the line after the mark, the second continuation line, has
*> none.
*> Fails if a compiler looks at the first or the last continuation line alone and accepts the
*> literal in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRMIDN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(8) VALUE "AB"-
    "CD"-
*> <<
    ""-
    "EF".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    STOP RUN.
