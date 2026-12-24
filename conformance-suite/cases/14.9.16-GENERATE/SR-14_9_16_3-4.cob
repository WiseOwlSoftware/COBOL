      *>--- conformance-case
      *> id: SR-14_9_16_3-4
      *> rules: [SR-14.9.16.3-4, 2014-FMT-13.4.4.1, 2014-SR-14.9.15.2-4]
      *> accept: {from: 2014}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:14.9.16.3 SR4 (GENERATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.16.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE IS GLOBAL
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT IS GLOBAL
           CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           CALL "INNERP"
           CALL "INNERP"
           TERMINATE RPT
           CLOSE RPT-FILE
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           GENERATE RPT
           DISPLAY "INNER GENERATED"
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
