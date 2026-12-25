*>--- conformance-case
*> id: pb184-group-value-strong-subject-ok
*> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1,
*>    2002-SR-13.16.61.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb184-group-value-strong-subject: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C275B95B5E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST IS TYPEDEF.
          05 SX PIC X(2).
          05 SY PIC X(2).
       01 GS TYPE ST VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY SX OF GS
           STOP RUN.
