      *>--- conformance-case
      *> id: c13r-picture-32-digits-numeric-flagged
      *> rules: [2002-SR-13.16.38.2-6, 2014-SR-13.18.40.2-11,
      *>     SR-13.18.40.3-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR14 "the number of digit positions described
      *> by character-string-1 shall range from 1 through 31."
      *> The numeric item has 32 digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPN32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N31 PIC 9(32).
       01  E31 PIC Z(30)9.
       01  B1 PIC B/9.
       01  N1 PIC N(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
