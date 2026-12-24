*>--- conformance-case
*> id: all-literal-of-an-alphanumeric-literal
*> rules: [SR-8.3.3.6.3-2, 2014-SR-8.3.1.2.5.2-2, 2002-SR-8.3.1.2.5.2-2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb71-all-literal-zero-length, pb9231-all-numeric-literal and pb9231-all-of-an-all-literal: literal-1 of ALL
*> literal-1 is the alphanumeric literal "A".
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8AC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 AR PIC X(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE ALL "A" TO AR.
    DISPLAY AR.
    STOP RUN.
