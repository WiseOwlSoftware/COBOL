      *>--- conformance-case
      *> id: pb5924-seg-all-sections-85-control
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of pb5924-seg-all-sections-85: the same program
      *> without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNSC.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "P0".
       S1 SECTION 50.
       P1.
           DISPLAY "P1".
           STOP RUN.
