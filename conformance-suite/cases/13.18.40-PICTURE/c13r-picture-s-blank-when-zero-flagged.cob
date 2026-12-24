      *>--- conformance-case
      *> id: c13r-picture-s-blank-when-zero-flagged
      *> rules: [2002-SR-13.16.38.2-18, 2014-SR-13.18.40.2-19,
      *>     SR-13.18.40.3-22, 2014-SR-13.18.8.2-1, SR-13.18.8.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-picture-strings-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR22 "Neither the symbol 'S' nor the symbol '*'
      *> shall be specified in character-string-1 when the BLANK WHEN
      *> ZERO clause is specified"
      *> for the subject of the entry. §2023:13.18.8.3 SR1 states the
      *> same of S. The entry has S and BLANK WHEN ZERO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RPBZS.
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
<<     01  Z2 PIC S99 BLANK WHEN ZERO.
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
