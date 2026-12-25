*>--- conformance-case
*> id: pb1415-value-all-zero-numeric-control
*> rules: [SR-8.3.3.6.3-1, 2014-SR-8.3.1.2.5.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb1415-value-all-zero-numeric:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1415VZ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
01 V6 PIC 9(3) VALUE ZEROES.
       01 V4 PIC 9.
          88 C4 VALUE ZERO.
       PROCEDURE DIVISION.
           IF V6 = 0 DISPLAY "OK" END-IF
           STOP RUN.
