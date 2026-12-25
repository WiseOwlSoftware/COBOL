      *>--- conformance-case
      *> id: pb184-group-value-subordinate-value
      *> rules: [SR-13.18.63.3-13, 2002-SR-13.16.61.2-11,
      *>    2014-SR-13.18.63.2-12, 1985-GR-VI.5.15.6-3]
      *> flag: {kind: syntax, at: {from: 85}, why: "the VALUE clause of the group item and its literal or its subordinate VALUE clause are written in the record"}
      *> control: pb184-group-value-subordinate-value-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR13: "If the VALUE clause is specified at the
      * group level, literal-1 shall be of the same category as the group
      * item or shall be a figurative constant that is permitted in a MOVE
      * statement to a receiving item of that category. The VALUE clause
      * shall not be specified at subordinate levels within this group."
      * (§2002:13.16.61.2 SR11 and §2014:13.18.63.2 SR12 say the same.)
      * This leg: B is subordinate to a group that has a VALUE clause and
      * has one of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "ABCD".
          05 A PIC X(2).
<<        05 B PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GV
           STOP RUN.
