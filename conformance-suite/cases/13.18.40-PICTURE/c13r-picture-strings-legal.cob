      *>--- conformance-case
      *> id: c13r-picture-strings-legal
      *> rules: [2002-SR-13.16.38.2-1, 2002-SR-13.16.38.2-12,
      *>     2002-SR-13.16.38.2-14, 2002-SR-13.16.38.2-15,
      *>     2002-SR-13.16.38.2-18, 2002-SR-13.16.38.2-20,
      *>     2002-SR-13.16.38.2-21, 2002-SR-13.16.38.2-22,
      *>     2002-SR-13.16.38.2-23, 2002-SR-13.16.38.2-24,
      *>     2002-SR-13.16.38.2-26, 2002-SR-13.16.38.2-27,
      *>     2002-SR-13.16.38.2-6, 2002-SR-13.16.38.2-9,
      *>     2014-SR-13.18.40.2-1, 2014-SR-13.18.40.2-11,
      *>     2014-SR-13.18.40.2-13, 2014-SR-13.18.40.2-15,
      *>     2014-SR-13.18.40.2-16, 2014-SR-13.18.40.2-19,
      *>     2014-SR-13.18.40.2-21, 2014-SR-13.18.40.2-22,
      *>     2014-SR-13.18.40.2-23, 2014-SR-13.18.40.2-24,
      *>     2014-SR-13.18.40.2-25, 2014-SR-13.18.40.2-27,
      *>     2014-SR-13.18.40.2-28, 2014-SR-13.18.40.2-8,
      *>     SR-13.18.40.3-1, SR-13.18.40.3-14, SR-13.18.40.3-16,
      *>     SR-13.18.40.3-18, SR-13.18.40.3-19, SR-13.18.40.3-22,
      *>     SR-13.18.40.3-24, SR-13.18.40.3-25, SR-13.18.40.3-26,
      *>     SR-13.18.40.3-27, SR-13.18.40.3-29, SR-13.18.40.3-30]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the PICTURE syntax rules whose
      *> violations are the flagged tests c13r-picture-*: each of those
      *> is this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPICL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05 G1A PIC X.
       01  N31 PIC 9(31).
       01  E31 PIC Z(30)9.
       01  B1 PIC B/9.
       01  P1 PIC 99P.
       01  S1 PIC S99.
       01  V1 PIC 99PPV.
       01  Z1 PIC ZZ9 BLANK WHEN ZERO.
       01  Z2 PIC 999 BLANK WHEN ZERO.
       01  F1 PIC $999.
       01  F2 PIC +999.
       01  F3 PIC 999+.
       01  F4 PIC 999CR.
       01  F5 PIC 99$.
       01  F6 PIC ZZ999.
       01  F7 PIC +$$$9.
       01  F8 PIC $$.99.
       01  N1 PIC N(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
