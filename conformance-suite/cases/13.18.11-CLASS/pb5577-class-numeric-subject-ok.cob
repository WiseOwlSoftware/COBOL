      *>--- conformance-case
      *> id: pb5577-class-numeric-subject-ok
      *> rules: [2002-SR-13.16.11.2-1, 2014-SR-13.18.11.2-1,
      *>    SR-13.18.11.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of pb5577-class-numeric-subject:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CN-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-REC.
          05 NUM      PIC X(4) CLASS IS NUMERIC.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
