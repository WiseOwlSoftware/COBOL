      *>--- conformance-case
      *> id: validation-entry-of-a-group-of-a-strong-type
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validation-entry-of-a-group-of-a-strong-type-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except "g) A type declaration described with the STRONG
      *> phrase, or a group item subordinate to such a type
      *> declaration."
      *> G is such a group item. The marked entry has the format 4,
      *> without a condition-name. A compiler that applies the rule
      *> to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VESTG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF STRONG.
           05  G.
<<         88  VALUE "AB" IS INVALID.
               10  F1 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
