      *>--- conformance-case
      *> id: pb184-group-value-justified
      *> rules: [SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
      *>    2014-SR-13.18.63.2-13, 1985-GR-VI.5.15.6-4]
      *> flag: {kind: syntax, at: {from: 85}, why: "the VALUE clause of the group item and the clauses of its subordinate items are written in the record"}
      *> control: pb184-group-value-justified-ok
      *> source-format: fixed
      *>---
      * §2023:13.18.63.3 SR14: "If a VALUE clause is specified at the
      * group level, subordinate items within that group shall not be
      * described with a JUSTIFIED or SYNCHRONIZED clause, and all data
      * items subordinate to an alphanumeric group item shall be
      * explicitly or implicitly described with usage DISPLAY."
      * (§2002:13.16.61.2 SR12 and §2014:13.18.63.2 SR13 say the same.)
      * This leg: J1 has a JUSTIFIED clause under a group that has a VALUE
      * clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB184N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GJ VALUE "ABCD".
<<        05 J1 PIC X(2) JUSTIFIED RIGHT.
          05 J2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GJ
           STOP RUN.
