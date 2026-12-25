      *>--- conformance-case
      *> id: pb5924-special-char-word-refused-85-control
      *> rules: [1985-SR-IV.2.1.7-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-special-char-word-refused-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SC2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE X = 1 + 2.
           IF X = 3 DISPLAY "OK".
           STOP RUN.
