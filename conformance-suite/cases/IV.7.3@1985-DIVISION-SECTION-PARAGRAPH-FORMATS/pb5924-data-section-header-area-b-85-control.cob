      *>--- conformance-case
      *> id: pb5924-data-section-header-area-b-85-control
      *> rules: [1985-SR-IV.7.3.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-data-section-header-area-b-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "S".
       PROCEDURE DIVISION.
       P1.
           DISPLAY X.
           STOP RUN.
