      *>--- conformance-case
      *> id: suite14-present-when-strong-group
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: present_when_on_a_group_item_of_a_weak_type
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.41.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item."
      *> G is a strongly-typed group, and has the clause. A
      *> strongly-typed group is of level 1 or subordinate to another
      *> type declaration with the STRONG phrase (§2014:13.18.57.2
      *> SR6), and an entry of level 1 has no PRESENT WHEN clause
      *> (§2014:13.16.2 SR20), so G is here subordinate as well.
      *> At 2023 the VALIDATE facility is obsolete, and its clauses may
      *> draw a diagnostic at this line for that alone, so the test is
      *> flagged at 2002 and 2014 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PWSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  INNER-T TYPEDEF STRONG.
           05  A PIC X.
       01  OUTER-T TYPEDEF STRONG.
<<         05  G TYPE INNER-T PRESENT WHEN W = "Y".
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
