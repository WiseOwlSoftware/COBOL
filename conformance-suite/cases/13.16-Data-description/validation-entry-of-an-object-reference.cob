      *>--- conformance-case
      *> id: validation-entry-of-an-object-reference
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the usage that gives the class is written in the
      *>    entry"}
      *> control: validation-entry-of-an-object-reference-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except a data item of the class object (exception e).
      *> The usage of O is OBJECT REFERENCE. The marked entry has the
      *> format 4, without a condition-name. A compiler that applies
      *> the rule to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE.
<<         88  VALUE 0 IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
