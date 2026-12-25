      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_1-3-control
      *> rules: [2002-SR-8.3.1.2.2.1-3, 2014-SR-8.3.1.2.2.1-3,
      *>    SR-8.3.3.3.2-3, 1985-SR-IV.4.2.2.2.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_2_1-3:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1.2 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
