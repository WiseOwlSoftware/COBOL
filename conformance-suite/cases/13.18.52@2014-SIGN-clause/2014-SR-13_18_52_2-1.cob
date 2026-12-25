      *>--- conformance-case
      *> id: 2014-SR-13_18_52_2-1
      *> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1,
      *>    SR-13.18.52.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_52_2-1-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR1 (§2014:13.18.52.2 SR1, §2002:13.16.50.2
      *> SR1):
      *> the SIGN clause may be specified for "an alphanumeric group
      *> item, national group item, or strongly-typed group item".
      *> G is a bit group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D52BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G GROUP-USAGE IS BIT SIGN IS LEADING.
           05  A PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
