      *>--- conformance-case
      *> id: c13r-blank-when-zero-clause-legal
      *> rules: [2014-SR-13.18.8.2-1, SR-13.18.8.3-1,
      *>     2002-SR-13.16.8.2-2, 2014-SR-13.18.8.2-2, SR-13.18.8.3-2,
      *>     1985-SR-VI.5.4.3-1, 1985-SR-VI.5.4.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the BLANK WHEN ZERO clause syntax
      *> rules whose violations are the flagged tests
      *> c13r-blank-when-zero-*: each of those is this program with one
      *> entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RBWZL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 G1 PIC 9(3).
       01  X PIC 9(3) BLANK WHEN ZERO.
       01  U PIC 9(3) USAGE DISPLAY BLANK WHEN ZERO.
       01  H USAGE DISPLAY.
           05 H1 PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
