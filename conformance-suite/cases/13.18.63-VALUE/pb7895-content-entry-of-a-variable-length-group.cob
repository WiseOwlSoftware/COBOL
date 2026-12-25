      *>--- conformance-case
      *> id: pb7895-content-entry-of-a-variable-length-group
      *> rules: [SR-13.18.63.3-1, 2014-SR-13.18.63.2-1]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb7895-content-entry-of-a-variable-length-group-control
      *> requires: [A.4.4, A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR1 and §2023:13.18.63.3 SR1, a rule of all
      *> formats: "The subject of the entry shall not be a
      *> strongly-typed group item or a variable-length group." D is a
      *> dynamic-capacity table, so G is a variable-length group, and
      *> the entry of level 88 has a VALUE clause of the
      *> content-validation format. Fails if the rule is applied to the
      *> VALUE clause of the group's own entry alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7895B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
<<        88 VALUE "AB" IS INVALID.
          05 F1 PIC X(2).
          05 D PIC X OCCURS DYNAMIC TO 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
