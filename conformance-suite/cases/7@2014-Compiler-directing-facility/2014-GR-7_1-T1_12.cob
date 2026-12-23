      *>--- conformance-case
      *> id: 2014-GR-7_1-T1_12
      *> rules: [2014-GR-7.1-T1.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.1 Table 1 row 12 (Compiler directing facility). A
      *> refusal: the rule forbids line 8 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL2652 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r27 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> The compilation unit begins only after REPLACE (text
      *> manipulation) has written its IDENTIFICATION DIVISION. The
      *> compilation stage reads that text, so the directive stands
      *> within a compilation unit (7.3.15.2 SR1): COBOL2652.
       REPLACE ==UNIT-A== BY ==IDENTIFICATION DIVISION.
           PROGRAM-ID. LSTAGE.==.
       UNIT-A
       >>LEAP-SECOND ON
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
