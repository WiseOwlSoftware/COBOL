      *>--- conformance-case
      *> id: 2002-GR-8_5_3-p4
      *> rules: [2002-GR-8.5.3-p4, 2014-GR-8.5.3-p4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 p4 (Data description and representation). A
      *> refusal: the rule forbids line 5 of the program below, and
      *> WiseOwl refuses it at 2002 with COBOL1529 there; a compiler
      *> that accepts it fails. Placed from the audit's draft, confirmed
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-TYPE TYPEDEF STRONG PIC X(5).
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY W.
           STOP RUN.
