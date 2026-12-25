      *>--- conformance-case
      *> id: present_when_on_a_group_item_of_a_weak_type
      *> rules: [SR-13.18.41.3-1, 2014-SR-13.18.41.2-1,
      *>    2002-SR-13.16.39.2-1, 2002-SR-13.14.2-13, SR-13.16.3-14,
      *>    2014-SR-13.16.2-14]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of suite14-present-when-strong-group: the same
      *> entry, PRESENT WHEN and all, in a type declaration without
      *> the STRONG phrase, so that no item here is strongly-typed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5P001.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE "Y".
       01  INNER-T TYPEDEF.
           05  A PIC X.
       01  OUTER-T TYPEDEF.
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
