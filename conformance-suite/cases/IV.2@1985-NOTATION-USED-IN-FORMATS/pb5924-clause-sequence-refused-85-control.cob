      *>--- conformance-case
      *> id: pb5924-clause-sequence-refused-85-control
      *> rules: [1985-SR-IV.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-clause-sequence-refused-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQ2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION.
       P1.
           DIVIDE 7 INTO 20 GIVING Q REMAINDER R.
           IF Q = 2 AND R = 6 DISPLAY "OK".
           STOP RUN.
