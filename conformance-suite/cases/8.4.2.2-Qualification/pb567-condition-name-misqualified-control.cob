*>--- conformance-case
*> id: pb567-condition-name-misqualified-control
*> rules: [SR-8.4.2.2.3-4, SR-8.4.2.2.3-5, SR-13.16.3-23,
*>    2014-SR-8.4.1.1.2-4, 2014-SR-8.4.1.1.2-5, 2014-SR-8.4.3.2-2,
*>    2014-SR-13.16.2-23, 2002-SR-8.4.1.1.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb567-condition-name-misqualified:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB567NEG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 S PIC X VALUE "A".
             88 IS-A VALUE "A".
       01 H1.
          05 HX PIC X.
       PROCEDURE DIVISION.
       MAIN.
    IF IS-A OF G1 DISPLAY "H1" END-IF
           STOP RUN.
