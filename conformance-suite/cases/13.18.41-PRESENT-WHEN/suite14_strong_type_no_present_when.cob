      *>--- conformance-case
      *> id: suite14_strong_type_no_present_when
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2014:13.18.41.2 SR1: "The PRESENT WHEN clause shall not be
      *> specified for a strongly-typed group item or any item
      *> subordinate to a strongly-typed group item."
      *> The control of suite14-present-when-strong-group and
      *> suite14-present-when-strong-subordinate. R is a strongly-typed
      *> group, G a strongly-typed group subordinate to it and A an
      *> item subordinate to G: none has the clause. B, of a group
      *> without a type, may have it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14PWSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  INNER-T TYPEDEF STRONG.
           05  A PIC X.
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
