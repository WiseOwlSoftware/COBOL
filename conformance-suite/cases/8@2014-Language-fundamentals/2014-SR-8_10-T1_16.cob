      *>--- conformance-case
      *> id: 2014-SR-8_10-T1_16
      *> rules: [2014-SR-8.10-T1.16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.10 Table 1 row 16 (Language fundamentals). A refusal:
      *> the rule forbids line 6 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1560 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r30 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       DATA DIVISION.
       SCREEN SECTION.
       01 SG.
          05 SI1 ERASE EOL.
       PROCEDURE DIVISION.
           STOP RUN.
