      *>--- conformance-case
      *> id: 2002-SR-8_3_2-3-2-control
      *> rules: [2002-SR-8.3.2-3, 2014-SR-8.3.2-3, SR-8.3.5-3,
      *>    1985-SR-IV.4.2.1-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_2-3-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO N1
           DISPLAY "OK".
           STOP RUN.
