      *>--- conformance-case
      *> id: pb5924-spelling-refused-85-control
      *> rules: [1985-SR-IV.2.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-spelling-refused-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KW2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           IF X GREATER THAN 0 DISPLAY "Y".
           STOP RUN.
