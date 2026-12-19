      *>--- conformance-case
      *> id: SR-13_18_57_3-15
      *> rules: [SR-13.18.57.3-15]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.3 SR15 (TYPE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.16.4 GR4c) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BODYGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  CHF TYPE IS CONTROL HEADING FINAL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "START".
       01  CFF TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CH-USE SECTION.
           USE BEFORE REPORTING CHF.
       CH-PARA.
           DISPLAY "BEFORE CH".
       CF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CF-PARA.
           DISPLAY "BEFORE CF".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE RPT
           GENERATE RPT
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "DONE"
           STOP RUN.
