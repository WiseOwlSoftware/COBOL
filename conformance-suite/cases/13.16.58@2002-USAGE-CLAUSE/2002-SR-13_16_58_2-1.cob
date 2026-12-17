      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-1
      *> rules: [2002-SR-13.16.58.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.2 SR1 (USAGE clause). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1747 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USG88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "Y".
           88  FLAG-ON VALUE "Y" USAGE DISPLAY.
       PROCEDURE DIVISION.
           IF FLAG-ON
               DISPLAY "ON"
           END-IF
           STOP RUN.
