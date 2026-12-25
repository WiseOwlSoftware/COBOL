      *>--- conformance-case
      *> id: r85-corresponding-into-a-reference-modified-group
      *> rules: [1985-GR-VI.6.4.3-4]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-corresponding-operands-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 rule 4: "Neither D1 nor D2 may be reference
      *> modified."
      *> D2 is reference modified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85CORR.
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
<<         MOVE CORRESPONDING G1 TO G2 (1:2).
           DISPLAY G2 W.
           STOP RUN.
