      *>--- conformance-case
      *> id: validation-entry-of-a-group-with-a-synchronized-item
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the SYNCHRONIZED clause of an item of the group is
      *>    in the source text"}
      *> control: validation-entry-of-a-group-with-a-synchronized-item-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except "d) A group containing items described with a
      *> JUSTIFIED or SYNCHRONIZED clause."
      *> X is SYNCHRONIZED. The marked entry has the format 4,
      *> without a condition-name. A compiler that applies the rule
      *> to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VESYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
<<         88  VALUE "ABCD" IS INVALID.
           05  X PIC 9(4) SYNCHRONIZED.
           05  Y PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
