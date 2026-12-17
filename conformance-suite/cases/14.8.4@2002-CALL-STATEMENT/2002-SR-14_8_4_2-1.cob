      *>--- conformance-case
      *> id: 2002-SR-14_8_4_2-1
      *> rules: [2002-SR-14.8.4.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.2 SR1 (CALL statement). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1681 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM  PIC 9(8) VALUE 12345678.
       01 WS-NAME PIC X(8) VALUE "SUBPROGX".
       PROCEDURE DIVISION.
           CALL WS-NUM
               ON EXCEPTION DISPLAY "NOT FOUND"
           END-CALL
           STOP RUN.
       END PROGRAM MAINPROG.
