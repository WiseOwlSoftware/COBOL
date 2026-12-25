      *>--- conformance-case
      *> id: pb5924-level-number-no-space-85-control
      *> rules: [1985-SR-IV.7.4-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-level-number-no-space-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVNSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 X PIC X(3) VALUE "NOS".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G.
           STOP RUN.
