      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1_2-1
      *> rules: [2002-SR-8.4.1.1.2-1, 2014-SR-8.4.1.1.2-1,
      *>    1985-SR-IV.4.3.8.1-L2.1, SR-8.4.2.2.3-1,
      *>    2014-SR-8.4.1.1-p1, SR-8.4.2.2.1-p1, 1985-SR-IV.4.3.8.1-3,
      *>    2002-SR-8.4.1.1-1, 2014-SR-8.4.1.1-1, SR-8.4.2.2.1-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-8_4_1_1_2-1-control
      *>---
      *> §2002:8.4.1.1.2 SR1 (Qualification). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1639 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. QUALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP-A.
           05 FLD PIC X(3) VALUE "AAA".
       01 GRP-B.
           05 FLD PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         DISPLAY FLD.
           STOP RUN.
