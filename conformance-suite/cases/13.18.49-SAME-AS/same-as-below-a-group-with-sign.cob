      *>--- conformance-case
      *> id: same-as-below-a-group-with-sign
      *> rules: [SR-13.18.49.3-9, 2014-SR-13.18.49.2-9,
      *>    2002-SR-13.16.47.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_below_a_group_without_sign
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR9: "A group item to which the subject of
      *> the entry is subordinate shall not contain a GROUP-USAGE,
      *> SIGN, or USAGE clause."
      *> The group above the SAME AS entry has a SIGN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5S002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  SA PIC S9(3).
       01  OUTER SIGN IS LEADING SEPARATE.
<<         05  W SAME AS SRC.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
