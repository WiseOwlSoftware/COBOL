      *>--- conformance-case
      *> id: 2002-SR-14_8_10_2-2
      *> rules: [2002-SR-14.8.10.2-2, 2014-SR-14.9.10.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.10.2 SR2 (DISPLAY statement). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0817 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MY-DEVICE PIC X.
       PROCEDURE DIVISION.
           DISPLAY "HELLO" UPON MY-DEVICE.
           STOP RUN.
