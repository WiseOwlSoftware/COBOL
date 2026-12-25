*>--- conformance-case
*> id: level88-alnum-value-boolean-ok
*> rules: [SR-13.18.63.3-10, SR-13.18.63.3-24, 2014-SR-13.18.63.2-6,
*>    2002-SR-13.16.61.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of level88-alnum-value-boolean: the same program without the
*> violation, accepted.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB09C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(2).
   88 W-ON VALUE B"01".
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
