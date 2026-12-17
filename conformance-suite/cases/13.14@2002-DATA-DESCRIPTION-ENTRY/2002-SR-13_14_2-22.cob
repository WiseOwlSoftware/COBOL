      *>--- conformance-case
      *> id: 2002-SR-13_14_2-22
      *> rules: [2002-SR-13.14.2-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.14.2 SR22 (Data description entry). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL1976 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           88 G-OK VALUE "AB".
           05 A PIC X(2) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           MOVE "AB" TO A
           DISPLAY "OK"
           STOP RUN.
