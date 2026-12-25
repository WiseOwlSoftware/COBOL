      *>--- conformance-case
      *> id: same_as_below_a_group_without_usage
      *> rules: [SR-13.18.49.3-9, 2014-SR-13.18.49.2-9,
      *>    2002-SR-13.16.47.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR9: "A group item to which the subject of
      *> the entry is subordinate shall not contain a GROUP-USAGE,
      *> SIGN, or USAGE clause."
      *> The control of 2002-SR-13_16_47_2-9-2: the same program with
      *> the violation removed (the enclosing group has no USAGE
      *> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C076.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05 SA PIC 9(3).
       01  OUTER.
           05 W SAME AS SRC.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
