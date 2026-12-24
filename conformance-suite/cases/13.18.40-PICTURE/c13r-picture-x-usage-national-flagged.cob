      *>--- conformance-case
      *> id: c13r-picture-x-usage-national-flagged
      *> rules: [2002-SR-13.16.38.2-27, 2014-SR-13.18.40.2-28,
      *>     SR-13.18.40.3-30]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR30 "The symbols 'A' and 'X' shall not be
      *> specified in character-string-1 when a USAGE NATIONAL clause is
      *> specified for the subject of the entry."
      *> The entry has X and USAGE NATIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPXNA.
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
<<     01  N1 PIC X(3) USAGE NATIONAL.
       01  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
