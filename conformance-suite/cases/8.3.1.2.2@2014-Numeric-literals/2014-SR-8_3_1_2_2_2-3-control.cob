      *>--- conformance-case
      *> id: 2014-SR-8_3_1_2_2_2-3-control
      *> rules: [2014-SR-8.3.1.2.2.2-3, SR-8.3.3.3.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-1]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-8_3_1_2_2_2-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6F-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
           MOVE 1.5E0002 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
