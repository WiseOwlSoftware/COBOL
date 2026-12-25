*>--- conformance-case
*> id: numval-c-locale-and-argument-2-control
*> rules: [FMT-15.68.2, 2014-FMT-15.63.1, 2002-FMT-15.55.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of numval-c-locale-and-argument-2: the same program with
*> argument-2 alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. NVCBOTHK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XF PIC X(3) VALUE "$12".
01 E PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION NUMVAL-C (XF "$") TO E
    DISPLAY "VALUE " E
    STOP RUN.
