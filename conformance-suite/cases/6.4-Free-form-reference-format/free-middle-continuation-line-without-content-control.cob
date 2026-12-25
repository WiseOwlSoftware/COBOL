*>--- conformance-case
*> id: free-middle-continuation-line-without-content-control
*> rules: [SR-6.4.2-p2, 2014-SR-6.4.1-p2, 2002-SR-6.3.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of free-middle-continuation-line-without-content: each of the four lines of the
*> literal holds a part of its content, and the literal is ABCDXYEF.
IDENTIFICATION DIVISION.
PROGRAM-ID. FRMIDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(8) VALUE "AB"-
    "CD"-
    "XY"-
    "EF".
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY X
    STOP RUN.
