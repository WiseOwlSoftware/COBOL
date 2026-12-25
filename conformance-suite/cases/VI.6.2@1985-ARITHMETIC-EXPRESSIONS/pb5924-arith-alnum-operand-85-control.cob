      *>--- conformance-case
      *> id: pb5924-arith-alnum-operand-85-control
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-arith-alnum-operand-85: the operand is a
      *> numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  AX PIC X(3) VALUE "001".
       01  NX PIC 9(3) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF NX + 1 = 2 DISPLAY "Y" ELSE DISPLAY "N".
           STOP RUN.
