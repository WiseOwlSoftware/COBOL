      *>--- conformance-case
      *> id: 2002-SR-14_8_27_2-2
      *> rules: [2002-SR-14.8.27.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.2 SR2 (PERFORM statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1646 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9V9 VALUE 2.
       01 N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
           PERFORM CNT TIMES
               DISPLAY "X"
           END-PERFORM
           STOP RUN.
