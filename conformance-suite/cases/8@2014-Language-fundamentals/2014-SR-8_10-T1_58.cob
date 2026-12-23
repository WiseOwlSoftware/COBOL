      *>--- conformance-case
      *> id: 2014-SR-8_10-T1_58
      *> rules: [2014-SR-8.10-T1.58]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.10 Table 1 row 58 (Language fundamentals). A refusal:
      *> the rule forbids line 10 of the program below, and WiseOwl
      *> refuses it at 2014 with COBOL1707 there; a compiler that
      *> accepts it fails. Placed from written and run by inventory-2014
      *> r30 by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R084SA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           SET SG ATTRIBUTE REVERSE-VIDEO ON.
           STOP RUN.
       END PROGRAM R084SA.
