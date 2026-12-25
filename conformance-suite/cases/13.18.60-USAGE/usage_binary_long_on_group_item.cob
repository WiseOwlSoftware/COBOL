      *>--- conformance-case
      *> id: usage_binary_long_on_group_item
      *> rules: [SR-13.18.60.3-14, 2014-SR-13.18.60.2-14,
      *>    2002-SR-13.16.58.2-13]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR14: "A USAGE clause with the MESSAGE-TAG,
      *> OBJECT REFERENCE, POINTER, FUNCTION-POINTER, or
      *> PROGRAM-POINTER phrase may be specified only for an elementary
      *> data item at level 1 or an elementary data item subordinate to
      *> a type declaration that includes the STRONG phrase."
      *> The control of usage-pointer-on-group-item: the same program
      *> with the violation removed (the group specifies a usage whose
      *> placement is free).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C020.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE BINARY-LONG.
           05  A.
           05  B.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
