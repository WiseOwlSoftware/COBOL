      *>--- conformance-case
      *> id: 1985-GR-VI_6_4_3-3
      *> rules: [1985-GR-VI.6.4.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_6_4_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 rule 3: "The description of D1 and D2 must not
      *> contain level-number 66, 77, or 88 or the USAGE IS INDEX
      *> clause."
      *> D1 is the level 66 item R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORR66G.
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
<<         MOVE CORRESPONDING R TO G2.
           DISPLAY A OF G2.
           STOP RUN.
