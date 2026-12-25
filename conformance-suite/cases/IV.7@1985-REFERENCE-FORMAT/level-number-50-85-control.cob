      *>--- conformance-case
      *> id: level-number-50-85-control
      *> rules: [1985-SR-IV.7.4-p6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-number-50-85: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 G1.
             49 G2 PIC X(3) VALUE "FTY".
       PROCEDURE DIVISION.
       P1.
           DISPLAY G2.
           STOP RUN.
