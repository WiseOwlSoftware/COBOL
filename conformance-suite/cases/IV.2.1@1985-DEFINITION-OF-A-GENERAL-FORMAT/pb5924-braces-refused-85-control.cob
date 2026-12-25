      *>--- conformance-case
      *> id: pb5924-braces-refused-85-control
      *> rules: [1985-SR-IV.2.1.4-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-braces-refused-85: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BR2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC XXX VALUE "ABA".
       PROCEDURE DIVISION.
       P1.
           INSPECT X REPLACING ALL "A" BY "B".
           DISPLAY X.
           STOP RUN.
