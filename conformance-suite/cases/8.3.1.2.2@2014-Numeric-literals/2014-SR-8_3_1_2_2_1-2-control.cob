      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_2_1-2-control
      *> rules: [2014-SR-8.3.1.2.2.1-2, 2002-SR-8.3.1.2.2.1-2,
      *>    SR-8.3.3.3.2-2, 1985-SR-IV.4.2.2.2.2-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_3_1_2_2_1-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6T3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE +5 TO X
           DISPLAY "OK"
           STOP RUN.
