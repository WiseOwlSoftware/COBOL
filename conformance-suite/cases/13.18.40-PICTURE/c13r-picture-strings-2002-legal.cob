      *>--- conformance-case
      *> id: c13r-picture-strings-2002-legal
      *> rules: [2002-SR-13.16.38.2-6, 2014-SR-13.18.40.2-11,
      *>    SR-13.18.40.3-14, 2002-SR-13.16.38.2-9,
      *>    2014-SR-13.18.40.2-8, 2002-SR-13.16.38.2-27,
      *>    2014-SR-13.18.40.2-28, SR-13.18.40.3-30, SR-13.18.40.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the PICTURE syntax rules whose
      *> violations are the flagged tests c13r-picture-*: each of those
      *> is this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPICL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N31 PIC 9(31).
       01  E31 PIC Z(30)9.
       01  B1 PIC B/9.
       01  N1 PIC N(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
