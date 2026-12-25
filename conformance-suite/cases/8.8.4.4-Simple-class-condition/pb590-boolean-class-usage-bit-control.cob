*>--- conformance-case
*> id: pb590-boolean-class-usage-bit-control
*> rules: [SR-8.8.4.4.3-3, 2014-SR-8.8.4.1.3.2-3, 2002-SR-8.8.4.1.3.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb590-boolean-class-usage-bit:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB590NG3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT PIC 1(4) USAGE BIT VALUE B"0101".
       PROCEDURE DIVISION.
       MAIN.
           IF BT = B"0101"
               DISPLAY "BOOL"
           END-IF
           STOP RUN.
