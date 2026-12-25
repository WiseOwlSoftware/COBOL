      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_3-3-usage-index
      *> rules: [1985-GR-VI.6.4.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_6_4_3-3-usage-index-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 rule 3: "The description of D1 and D2 must not
      *> contain level-number 66, 77, or 88 or the USAGE IS INDEX
      *> clause."
      *> D2 has the USAGE IS INDEX clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRIXG.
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
<<         ADD CORRESPONDING G2 TO GI.
           DISPLAY G3.
           STOP RUN.
