      *>--- conformance-case
      *> id: validation-entry-of-an-index-item
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the usage that gives the class is written in the
      *>    entry"}
      *> control: validation-entry-of-an-index-item-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except "A data item of the class index" (exception e).
      *> The usage of IX is INDEX. The marked entry has the format 4,
      *> without a condition-name. A compiler that applies the rule
      *> to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IX USAGE INDEX.
<<         88  VALUE 1 IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
