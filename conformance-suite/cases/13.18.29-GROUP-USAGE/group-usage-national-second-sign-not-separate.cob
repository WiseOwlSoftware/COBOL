      *>--- conformance-case
      *> id: group-usage-national-second-sign-not-separate
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_national_two_separate_signs
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR3 (§2014:13.18.29.2 SR3, §2002:13.16.27.2
      *> SR3): "Any signed numeric data items shall be described with
      *> the SIGN IS SEPARATE clause."
      *> The first signed item, A, has the clause. The second, B, does
      *> not. A compiler that checks only the first signed item, or is
      *> satisfied with one SEPARATE sign in the group, accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUSGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC S9(2) SIGN IS LEADING SEPARATE.
<<         05  B PIC S9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
