      *>--- conformance-case
      *> id: same_as_below_a_group_without_sign
      *> rules: [SR-13.18.49.3-9, 2014-SR-13.18.49.2-9,
      *>    2002-SR-13.16.47.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR9: "A group item to which the subject of
      *> the entry is subordinate shall not contain a GROUP-USAGE,
      *> SIGN, or USAGE clause."
      *> The control of same-as-below-a-group-with-sign: the same
      *> program with the violation removed (the enclosing group has no
      *> SIGN clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C078.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  SA PIC S9(3).
       01  OUTER.
           05  W SAME AS SRC.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
