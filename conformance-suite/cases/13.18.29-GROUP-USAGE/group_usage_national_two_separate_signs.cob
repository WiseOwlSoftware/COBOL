      *>--- conformance-case
      *> id: group_usage_national_two_separate_signs
      *> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3,
      *>    2002-SR-13.16.27.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of group-usage-national-second-sign-not-separate:
      *> the second signed item has the clause too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUSGN2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE NATIONAL.
           05  A PIC S9(2) SIGN IS LEADING SEPARATE.
           05  B PIC S9(2) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
