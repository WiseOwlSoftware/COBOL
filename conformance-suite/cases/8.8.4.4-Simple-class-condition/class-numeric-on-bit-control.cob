*>--- conformance-case
*> id: class-numeric-on-bit-control
*> rules: [SR-8.8.4.4.3-8, 2002-SR-8.8.4.1.3.2-2,
*>    2014-SR-8.8.4.1.3.2-8]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> class-numeric-on-bit:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB10-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-BIT PIC 1(4) USAGE BIT VALUE B"0101".
PROCEDURE DIVISION.
MAIN.
    IF W-BIT = B"0101" DISPLAY "N".
    STOP RUN.
