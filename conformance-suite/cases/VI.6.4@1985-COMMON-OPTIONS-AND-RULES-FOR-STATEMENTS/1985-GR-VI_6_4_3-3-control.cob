      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_3-3-control
      *> rules: [1985-GR-VI.6.4.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_6_4_3-3: D1 is the level 01 group
      *> that R renames.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORR66GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  A PIC X VALUE "P".
           05  B PIC X VALUE "S".
       66  R RENAMES A OF G1 THRU B OF G1.
       01  G2.
           05  A PIC X VALUE "R".
       PROCEDURE DIVISION.
       P1.
           MOVE CORRESPONDING G1 TO G2.
           DISPLAY A OF G2.
           STOP RUN.
