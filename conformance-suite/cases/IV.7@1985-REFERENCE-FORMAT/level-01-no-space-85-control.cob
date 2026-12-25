      *>--- conformance-case
      *> id: level-01-no-space-85-control
      *> rules: [1985-SR-IV.7.4-p7, 1985-SR-IV.7.4-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-01-no-space-85: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVN1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X(3) VALUE "NOS".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
