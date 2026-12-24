      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_85
      *> rules: [2002-GR-14.5.12.1.5-T14.85, 2014-GR-14.6.12.1.5-T14.96]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 85 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-INACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTINACT.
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
       01  RPT-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           DISPLAY "BEFORE"
           TERMINATE RPT
           DISPLAY "AFTER"
           CLOSE RPT-FILE
           STOP RUN.
