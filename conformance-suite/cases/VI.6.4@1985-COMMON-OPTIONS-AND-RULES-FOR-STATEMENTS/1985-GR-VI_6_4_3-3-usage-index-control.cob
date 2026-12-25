      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_3-3-usage-index-control
      *> rules: [1985-GR-VI.6.4.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_6_4_3-3-usage-index: D2 is a group
      *> without the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRIXGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GI USAGE IS INDEX.
           05  X1.
       01  G2.
           05  X1 PIC 9 VALUE 2.
       01  G3.
           05  X1 PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P1.
           ADD CORRESPONDING G2 TO G3.
           DISPLAY G3.
           STOP RUN.
