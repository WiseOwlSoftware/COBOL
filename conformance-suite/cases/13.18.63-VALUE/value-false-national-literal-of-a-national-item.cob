      *>--- conformance-case
      *> id: value-false-national-literal-of-a-national-item
      *> rules: [SR-13.18.63.3-5, 2014-SR-13.18.63.2-5,
      *>    2002-SR-13.16.61.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> value-false-alphanumeric-literal-of-a-national-item: both
      *> literals are national, and SET TO FALSE stores the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M52FLNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC N(2) VALUE N"AB".
          88 C-AB VALUE N"AB" WHEN SET TO FALSE IS N"CD".
       PROCEDURE DIVISION.
       MAIN-P.
           IF C-AB DISPLAY "C-AB" END-IF
           SET C-AB TO FALSE
           IF C = N"CD" AND NOT C-AB DISPLAY "DONE" END-IF
           STOP RUN.
