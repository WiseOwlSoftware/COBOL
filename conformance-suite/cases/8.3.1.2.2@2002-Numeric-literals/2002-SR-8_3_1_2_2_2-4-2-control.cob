      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-4-2-control
      *> rules: [2002-SR-8.3.1.2.2.2-4, 2014-SR-8.3.1.2.2.2-4,
      *>    SR-8.3.3.3.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_3_1_2_2_2-4-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(5)V99.
       01 XE PIC -(5)9.99.
       PROCEDURE DIVISION.
           MOVE 0.0E0 TO X
           MOVE X TO XE
           DISPLAY XE
           STOP RUN.
