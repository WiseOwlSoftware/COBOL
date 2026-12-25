*>--- conformance-case
*> id: class-alphabetic-on-boolean-control
*> rules: [SR-8.8.4.4.3-4, 2014-SR-8.8.4.1.3.2-4, 2002-SR-8.8.4.1.3.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> class-alphabetic-on-boolean:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB11-C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(4) VALUE B"0101".
PROCEDURE DIVISION.
MAIN.
    IF W-B IS BOOLEAN DISPLAY "A".
    STOP RUN.
