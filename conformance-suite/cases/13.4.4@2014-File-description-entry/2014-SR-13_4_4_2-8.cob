      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-8
      *> rules: [2014-SR-13.4.4.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR8 (File description entry). A refusal: the
      *> rule forbids line 19 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2371 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-13.4.4.2-8: OPEN I-O of a report file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "DRIOR1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD R1 REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       REPORT SECTION.
       RD RPT.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       M.
           OPEN I-O R1
           CLOSE R1
           DISPLAY "RAN".
           STOP RUN.
