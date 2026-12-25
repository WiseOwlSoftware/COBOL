      *>--- conformance-case
      *> id: c13r-picture-strings-legal
      *> rules: [2002-SR-13.16.38.2-1, 2014-SR-13.18.40.2-1,
      *>     SR-13.18.40.3-1, 2002-SR-13.16.38.2-12,
      *>     2014-SR-13.18.40.2-13, SR-13.18.40.3-16,
      *>     2002-SR-13.16.38.2-14, 2014-SR-13.18.40.2-15,
      *>     SR-13.18.40.3-18, 2002-SR-13.16.38.2-15,
      *>     2014-SR-13.18.40.2-16, SR-13.18.40.3-19,
      *>     2002-SR-13.16.38.2-18, 2014-SR-13.18.40.2-19,
      *>     SR-13.18.40.3-22, 2014-SR-13.18.8.2-1, SR-13.18.8.3-1,
      *>     2002-SR-13.16.38.2-20, 2014-SR-13.18.40.2-21,
      *>     SR-13.18.40.3-24, 2002-SR-13.16.38.2-21,
      *>     2014-SR-13.18.40.2-22, SR-13.18.40.3-25,
      *>     2002-SR-13.16.38.2-22, 2014-SR-13.18.40.2-23,
      *>     2002-SR-13.16.38.2-23, 2014-SR-13.18.40.2-24,
      *>     SR-13.18.40.3-26, 2002-SR-13.16.38.2-24,
      *>     2014-SR-13.18.40.2-25, SR-13.18.40.3-27,
      *>     2002-SR-13.16.38.2-26, 2014-SR-13.18.40.2-27,
      *>     SR-13.18.40.3-29, 1985-GR-VI.5.9.4-8, 1985-GR-VI.5.9.5-7,
      *>     1985-SR-VI.5.9.3-1, 1985-SR-VI.5.9.3-7, 1985-GR-VI.5.9.5-6,
      *>     1985-GR-VI.5.9.5-9]
      *> accept: {from: 85}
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
       01  P1 PIC 99P.
       01  S1 PIC S99.
       01  V1 PIC 99PPV.
       01  Z1 PIC ZZ9 BLANK WHEN ZERO.
       01  Z2 PIC 999 BLANK WHEN ZERO.
       01  F1 PIC $999.
       01  F2 PIC +999.
       01  F3 PIC 999+.
       01  F4 PIC 999CR.
       01  F5 PIC $99.
       01  F6 PIC ZZ999.
       01  F7 PIC +$$$9.
       01  F8 PIC $$.99.
       01  P2 PIC 99.9.
       01  V2 PIC 9V99.
       01  Z3 PIC ZZ9.
       01  S2 PIC +999.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
