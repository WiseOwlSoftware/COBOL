      *>--- conformance-case
      *> id: SR-13_18_53_3-8
      *> rules: [SR-13.18.53.3-8]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.53.3 SR8 (SOURCE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.53.3 SR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-A          PIC X(5).
           05  WS-B          PIC X(5).
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1      PIC X(10) SOURCE WS-GRP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE "ABCDE" TO WS-A
           MOVE "FGHIJ" TO WS-B
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "FIXED GROUP SOURCE ACCEPTED"
           STOP RUN.
