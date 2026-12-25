      *>--- conformance-case
      *> id: pb5924-concatenation-refused-85-control
      *> rules: [1985-SR-IV.4.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-concatenation-refused-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CC1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "AB" X.
           STOP RUN.
