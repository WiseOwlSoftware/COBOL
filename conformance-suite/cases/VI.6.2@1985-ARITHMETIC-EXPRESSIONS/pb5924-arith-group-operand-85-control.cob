      *>--- conformance-case
      *> id: pb5924-arith-group-operand-85-control
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-arith-group-operand-85: the operand is
      *> the elementary item of the group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  G.
           05  GE PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = GE + 1.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
