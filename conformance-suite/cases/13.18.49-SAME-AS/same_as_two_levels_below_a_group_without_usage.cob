      *>--- conformance-case
      *> id: same_as_two_levels_below_a_group_without_usage
      *> rules: [2002-SR-13.16.47.2-9, 2014-SR-13.18.49.2-9,
      *>    SR-13.18.49.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> same-as-two-levels-below-a-group-with-usage:
      *> OUTR has no USAGE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEOUTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC 9(3).
       01  OUTR.
           05  MID.
               10  W SAME AS SRC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
