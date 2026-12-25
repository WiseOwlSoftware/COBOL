      *>--- conformance-case
      *> id: validation-entry-of-a-renames-entry
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the level-number 66 of the entry before the marked
      *>    one is in the source text"}
      *> control: validation-entry-of-a-renames-entry-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except "b) A level 66 entry."
      *> The entry follows a RENAMES entry. The marked entry has the
      *> format 4, without a condition-name. A compiler that applies
      *> the rule to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEREN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
       66  R1 RENAMES A THRU B.
<<         88  VALUE "CD" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
