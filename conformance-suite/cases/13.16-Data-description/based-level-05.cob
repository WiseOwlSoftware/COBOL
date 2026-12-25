*>--- conformance-case
*> id: based-level-05
*> rules: [2002-SR-13.14.2-15, 2014-SR-13.16.2-16, SR-13.16.3-16]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: based-level-05-ok
*> source-format: free
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPT07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 B PIC X(5) BASED.  *> <<
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
