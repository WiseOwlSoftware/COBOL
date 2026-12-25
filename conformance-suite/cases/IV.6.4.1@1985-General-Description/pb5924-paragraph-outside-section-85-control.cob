      *>--- conformance-case
      *> id: pb5924-paragraph-outside-section-85-control
      *> rules: [1985-SR-IV.6.4.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-paragraph-outside-section-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PARNOSEC-C.
       PROCEDURE DIVISION.
       S0 SECTION.
       P0.
           DISPLAY "A".
       S1 SECTION.
       P1.
           DISPLAY "B".
           STOP RUN.
