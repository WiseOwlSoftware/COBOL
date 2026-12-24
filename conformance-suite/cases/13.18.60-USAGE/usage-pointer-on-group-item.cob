      *>--- conformance-case
      *> id: usage-pointer-on-group-item
      *> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
      *>    2002-SR-13.16.58.2-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_binary_long_on_group_item
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
      *> PROGRAM-POINTER phrase may be specified only for an elementary
      *> data item at level 1 or an elementary data item subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> The USAGE POINTER clause is written for a group item, whose
      *> subordinate items are at level 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5U008.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G USAGE POINTER.
           05  A.
           05  B.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
