      *>--- conformance-case
      *> id: 2002-GR-14_8_15_3-7
      *> rules: [2002-GR-14.8.15.3-7, 2014-GR-14.9.15.3-7]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.3 GR7 (GENERATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GENINACT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       INACT SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-INACTIVE.
       INACT-1.
           DISPLAY "REPORT INACTIVE".
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           OPEN OUTPUT RPT-FILE.
           GENERATE DTL.
           DISPLAY "NOT REACHED".
           CLOSE RPT-FILE.
           STOP RUN.
