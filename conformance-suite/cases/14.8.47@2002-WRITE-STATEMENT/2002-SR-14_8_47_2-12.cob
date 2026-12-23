      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-12
      *> rules: [2002-SR-14.8.47.2-12, 2014-SR-14.9.47.2-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR12 (WRITE statement). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL2577 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. F12R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "F12RPT.OUT".
           SELECT SEQF ASSIGN TO "F12SEQ.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPTF REPORT IS RPT.
       FD  SEQF.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS PIC X(10) VALUE "ABC".
       REPORT SECTION.
       RD  RPT.
       01  TYPE DETAIL.
           05 LINE PLUS 1 COLUMN 1 PIC X(3) SOURCE WS.
       PROCEDURE DIVISION.
           OPEN OUTPUT RPTF SEQF
           WRITE FILE RPTF FROM WS
           CLOSE RPTF SEQF
           DISPLAY "DONE"
           STOP RUN.
