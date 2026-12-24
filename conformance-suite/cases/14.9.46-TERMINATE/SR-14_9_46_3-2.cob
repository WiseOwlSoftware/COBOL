      *>--- conformance-case
      *> id: SR-14_9_46_3-2
      *> rules: [SR-14.9.46.3-2, 2014-SR-14.9.42.2-2]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.46.3 SR2 (TERMINATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:13.14.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1 IS GLOBAL.
       01  DETAIL-LINE TYPE IS DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT-1
           GENERATE DETAIL-LINE
           DISPLAY "GENERATED"
           CALL "INNERPGM"
           CLOSE RPT-FILE
           DISPLAY "CLOSED"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       PROCEDURE DIVISION.
           TERMINATE RPT-1
           DISPLAY "TERMINATED"
           GOBACK.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
