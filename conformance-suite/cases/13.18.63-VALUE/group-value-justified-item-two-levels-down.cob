      *>--- conformance-case
      *> id: group-value-justified-item-two-levels-down
      *> rules: [SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
      *>    2014-SR-13.18.63.2-13, 1985-GR-VI.5.15.6-4]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the VALUE clause of the group item and the clauses of its subordinate items are written in the record"}
      *> control: group-value-justified-item-two-levels-down-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR4: "The VALUE clause must not be specified
      *> for a group item containing items subordinate to it with
      *> descriptions including JUSTIFIED, SYNCHRONIZED or USAGE (other
      *> than USAGE IS DISPLAY)." §2023:13.18.63.3 SR14
      *> (§2002:13.16.61.2 SR12, §2014:13.18.63.2 SR13): "subordinate
      *> items within that group shall not be described with a JUSTIFIED
      *> or SYNCHRONIZED clause". J is subordinate to H, which is
      *> subordinate to G, the group with the VALUE clause. Fails if
      *> only the entries directly subordinate to G are examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GVJ2LV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "ABCD".
           05  H.
<<             10  J PIC X(2) JUSTIFIED RIGHT.
               10  K PIC X(2).
       PROCEDURE DIVISION.
       P1.
           DISPLAY J.
           DISPLAY K.
           STOP RUN.
