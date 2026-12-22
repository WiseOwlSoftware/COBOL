      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-5
      *> rules: [2002-SR-12.2.6.2-5, 2014-SR-12.3.6.2-5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR5 (SPECIAL-NAMES paragraph). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL2243 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR5W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS SW1-ON.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTF ASSIGN TO "sr5w.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRTF.
       01 PR PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT PRTF.
           MOVE "X" TO PR.
           WRITE PR AFTER ADVANCING SW1.
           CLOSE PRTF.
           DISPLAY "DONE".
           STOP RUN.
