      *>--- conformance-case
      *> id: same-as-two-levels-below-a-group-with-usage
      *> rules: [2002-SR-13.16.47.2-9, 2014-SR-13.18.49.2-9,
      *>    SR-13.18.49.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_two_levels_below_a_group_without_usage
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR9: "A group item to which the subject of the
      *> entry is subordinate shall not contain a GROUP-USAGE, SIGN, or
      *> USAGE clause."
      *> OUTR has the USAGE clause; MID, the group directly above the entry,
      *> has none. Fails if only the parent of the entry is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEOUTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC PIC 9(3).
       01  OUTR USAGE BINARY.
           05  MID.
<<             10  W SAME AS SRC.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
