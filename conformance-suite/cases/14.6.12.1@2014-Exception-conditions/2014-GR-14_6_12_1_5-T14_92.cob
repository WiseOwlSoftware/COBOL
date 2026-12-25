      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_92
      *> rules: [2014-GR-14.6.12.1.5-T14.92, GR-14.6.13.1.6-T13.117,
      *>    2002-GR-14.5.12.1.5-T14.81]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 92 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-REPORT-ACTIVE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTACT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-ACTIVE.
       ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-ACTIVE"
               DISPLAY "EC-REPORT-ACTIVE"
           ELSE
               DISPLAY "OTHER EXCEPTION"
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           DISPLAY "FIRST INITIATE OK"
           INITIATE RPT
           DISPLAY "NOT REACHED"
           STOP RUN.
