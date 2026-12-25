      *>--- conformance-case
      *> id: pb5924-level-01-area-b-85-control
      *> rules: [1985-SR-IV.7.4-p8, 1985-SR-IV.7.4-p7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-level-01-area-b-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV1BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
