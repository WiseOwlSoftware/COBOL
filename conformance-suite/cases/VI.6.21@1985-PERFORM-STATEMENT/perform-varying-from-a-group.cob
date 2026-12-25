      *>--- conformance-case
      *> id: perform-varying-from-a-group
      *> rules: [1985-SR-VI.6.21.3-4, 2002-SR-14.8.27.2-2,
      *>    2014-SR-14.9.27.2-2, SR-14.9.28.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: perform-varying-from-a-group-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.21.3 SR4: "Each identifier represents a numeric
      *> elementary item described in the Data Division."
      *> (§2002:14.8.27.2 SR2, §2014:14.9.27.2 SR2 and §2023:14.9.28.3
      *> SR2: "Each identifier shall reference a numeric elementary item
      *> described in the data division.") The identifier of the FROM
      *> phrase is the group item G, whose one item is numeric. Fails if
      *> a group item is taken for its digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFVGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  G.
           05  G1 PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 VARYING N FROM G BY 1 UNTIL N > 2.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
