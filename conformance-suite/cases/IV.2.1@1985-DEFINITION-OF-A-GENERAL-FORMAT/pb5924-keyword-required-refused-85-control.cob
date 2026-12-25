      *>--- conformance-case
      *> id: pb5924-keyword-required-refused-85-control
      *> rules: [1985-SR-IV.2.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-keyword-required-refused-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KW1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO X.
           DISPLAY X.
           STOP RUN.
