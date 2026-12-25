      *>--- conformance-case
      *> id: pb184-group-value-non-display
      *> rules: [SR-13.18.63.3-14, 2014-SR-13.18.63.2-13,
      *>    2002-SR-13.16.61.2-12, 1985-GR-VI.5.15.6-4]
      *> flag: {kind: syntax, at: {from: 85}, why: "the VALUE clause of the group item and the clauses of its subordinate items are written in the record"}
      *> control: pb184-group-value-non-display-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR14: "If a VALUE clause is specified at the
      * group level, subordinate items within that group shall not be
      * described with a JUSTIFIED or SYNCHRONIZED clause, and all data
      * items subordinate to an alphanumeric group item shall be
      * explicitly or implicitly described with usage DISPLAY."
      * (§2002:13.16.61.2 SR12 and §2014:13.18.63.2 SR13 say the same.)
      * This leg: GB is subordinate to an alphanumeric group with a VALUE
      * clause and is not of usage DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "40537".
<<        05 GB PIC 9 COMP OCCURS 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
