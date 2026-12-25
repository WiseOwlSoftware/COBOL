      *>--- conformance-case
      *> id: picture-32-digits-on-both-sides-of-the-point
      *> rules: [SR-13.18.40.3-14, 2014-SR-13.18.40.2-11,
      *>     2002-SR-13.16.38.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-2002-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR14: "the number of digit positions
      *> described by character-string-1 shall range from 1 through
      *> 31." 16 digit positions before the assumed decimal point and
      *> 16 after it are 32. Fails if the digit positions of one side
      *> alone are counted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PIC32BS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N31 PIC 9(16)V9(16).
       01  E31 PIC Z(30)9.
       01  B1 PIC B/9.
       01  N1 PIC N(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
