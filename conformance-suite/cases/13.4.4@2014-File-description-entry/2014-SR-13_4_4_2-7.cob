      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-7
      *> rules: [2014-SR-13.4.4.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR7 (File description entry). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2578 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-13.4.4.2-7: constant entry under a report FD; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "DRCR1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD R1 REPORT IS RPT.
       01 K1 CONSTANT AS 5.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       REPORT SECTION.
       RD RPT.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
