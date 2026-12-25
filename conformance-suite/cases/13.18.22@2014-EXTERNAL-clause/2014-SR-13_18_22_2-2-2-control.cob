      *>--- conformance-case
      *> id: 2014-SR-13_18_22_2-2-2-control
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>    2002-SR-13.16.20.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_22_2-2-2: the same program with
      *> the violation removed (the record has the name TWO).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UQFDFDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F IS EXTERNAL AS "ONE".
       01 FR PIC X.
       WORKING-STORAGE SECTION.
       01 HR PIC X IS EXTERNAL AS "TWO".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
