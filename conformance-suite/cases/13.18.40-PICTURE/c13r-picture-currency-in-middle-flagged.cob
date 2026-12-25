      *>--- conformance-case
      *> id: c13r-picture-currency-in-middle-flagged
      *> rules: [2002-SR-13.16.38.2-23, 2014-SR-13.18.40.2-24,
      *>    SR-13.18.40.3-26, 1985-GR-VI.5.9.5-6, 2002-SR-13.16.38.5-p2,
      *>    2014-SR-13.18.40.5-p2, SR-13.18.40.6-p2,
      *>    1985-SR-VI.5.9.6-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "The picture character-string shows the violation"}
      *> control: c13r-picture-strings-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR26 "the currency symbol, when used, shall be
      *> either the leftmost symbol in character-string-1"
      *> or the rightmost one, apart from a sign, CR or DB beside it. The
      *> currency symbol of 9$9 is between two digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPCUM.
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
<<     01  F5 PIC 9$9.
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
