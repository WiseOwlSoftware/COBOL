      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-8-7
      *> rules: [2014-SR-13.4.4.2-8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR8 (File description entry). A refusal: the
      *> rule forbids line 21 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2577 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Witness for 2014-SR-13.4.4.2-8: DELETE names a report
      *> file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPDELETE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "rfdelete.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01 W PIC X(5).
       REPORT SECTION.
       RD RPT.
       01 DL TYPE DETAIL LINE PLUS 1.
          05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT RPF
           DELETE RPF RECORD
           CLOSE RPF
           STOP RUN.
