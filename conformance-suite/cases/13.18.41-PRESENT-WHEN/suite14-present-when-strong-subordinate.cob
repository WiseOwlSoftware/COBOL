      *>--- conformance-case
      *> id: suite14-present-when-strong-subordinate
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: suite14_strong_type_no_present_when
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2014:13.18.41.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item."
      *> A is subordinate to the strongly-typed groups G and R, and has
      *> the clause.
      *> At 2023 the VALIDATE facility is obsolete, and its clauses may
      *> draw a diagnostic at this line for that alone, so the test is
      *> flagged at 2002 and 2014 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PWSS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  INNER-T TYPEDEF STRONG.
<<         05  A PIC X PRESENT WHEN W = "Y".
       01  OUTER-T TYPEDEF STRONG.
           05  G TYPE INNER-T.
       01  R TYPE OUTER-T.
       01  WEAK.
           05  B PIC X PRESENT WHEN W = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO A OF G OF R
           MOVE "B" TO B
           VALIDATE WEAK
           DISPLAY A OF G OF R B
           STOP RUN.
