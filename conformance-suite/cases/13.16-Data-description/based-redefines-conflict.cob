*>--- conformance-case
*> id: based-redefines-conflict
*> rules: [2002-SR-13.14.2-3, 2014-SR-13.16.2-3, SR-13.16.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: based-redefines-conflict-ok
*> source-format: free
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT06.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5).
01 B REDEFINES W PIC X(5) BASED.  *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
