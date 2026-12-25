      *>--- conformance-case
      *> id: 1985-SR-IV_4_3_2_1-p1-control
      *> rules: [1985-SR-IV.4.3.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-IV_4_3_2_1-p1: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL50-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           49  G1            PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
