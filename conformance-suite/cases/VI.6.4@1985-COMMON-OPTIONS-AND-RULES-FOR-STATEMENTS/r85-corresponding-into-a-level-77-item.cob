      *>--- conformance-case
      *> id: r85-corresponding-into-a-level-77-item
      *> rules: [1985-GR-VI.6.4.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-corresponding-operands-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 rule 3: "The description of D1 and D2 must not
      *> contain level-number 66, 77, or 88 or the USAGE IS INDEX
      *> clause."
      *> D2 is the level 77 item W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85COR7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  W PIC X(2) VALUE "ZZ".
       01  G1.
           05  A PIC X VALUE "P".
               88  C VALUE "P".
           05  B PIC X VALUE "S".
       01  G2.
           05  A PIC X VALUE "R".
           05  B PIC X VALUE "T".
       PROCEDURE DIVISION.
       P1.
<<         MOVE CORRESPONDING G1 TO W.
           DISPLAY G2 W.
           STOP RUN.
