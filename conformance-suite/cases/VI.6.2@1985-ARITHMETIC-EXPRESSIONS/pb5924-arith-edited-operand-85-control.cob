      *>--- conformance-case
      *> id: pb5924-arith-edited-operand-85-control
      *> rules: [1985-SR-VI.6.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-arith-edited-operand-85: the operand is
      *> a numeric item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5924BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(3) VALUE 5.
       01  M PIC 9(3) VALUE 7.
       01  ED PIC ZZ9 VALUE "  7".
       PROCEDURE DIVISION.
       P1.
           COMPUTE N = M + 1.
           IF N = 8 DISPLAY "EIGHT" ELSE DISPLAY "NOT EIGHT".
           STOP RUN.
