      *>--- conformance-case
      *> id: 1985-SR-VI_6_4_4-2-control
      *> rules: [1985-SR-VI.6.4.4-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_4_4-2: the operands make 18
      *> digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMPTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(18) VALUE 1.
       01  B PIC V9 VALUE 0.
       01  C PIC 9(18) VALUE 2.
       01  X PIC X(18).
       PROCEDURE DIVISION.
       P1.
           ADD A TO C.
           MOVE C TO X.
           DISPLAY X.
           STOP RUN.
