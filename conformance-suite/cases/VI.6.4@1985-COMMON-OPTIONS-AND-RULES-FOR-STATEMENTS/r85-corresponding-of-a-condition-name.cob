      *>--- conformance-case
      *> id: r85-corresponding-of-a-condition-name
      *> rules: [1985-GR-VI.6.4.3-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-corresponding-operands-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 rule 3: "The description of D1 and D2 must not
      *> contain level-number 66, 77, or 88 or the USAGE IS INDEX
      *> clause."
      *> D1 is the condition-name C, of level 88.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85COR8.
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
<<         MOVE CORRESPONDING C TO G2.
           DISPLAY G2 W.
           STOP RUN.
