      *>--- conformance-case
      *> id: 1985-GR-VI_6_19_4-3-control
      *> rules: [1985-GR-VI.6.19.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_6_19_4-3: the figurative constant is
      *> ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVETC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N PIC 9(3).
       PROCEDURE DIVISION.
       P1.
           MOVE ZERO TO N.
           DISPLAY G.
           STOP RUN.
