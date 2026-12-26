*>--- conformance-case
*> id: line-counter-receiving-operand-of-add
*> rules: [SR-8.4.3.15.3-3, 2014-SR-8.4.2.15.2-3, 2002-SR-8.4.2.14.2-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb429-line-counter-receiving-control
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:8.4.3.15.3 SR3 (§2014:8.4.2.15.2 SR3, §2002:8.4.2.14.2 SR3):
*> "LINE-COUNTER shall not be referenced as a receiving operand." The
*> marked ADD statement stores its result in LINE-COUNTER.
*> A compiler that checks only the receiving operand of MOVE fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDLINECTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "addlinectr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W PIC 9999 VALUE 0.
       REPORT SECTION.
       RD  RPT1 PAGE LIMIT 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE RPT1.
           GENERATE DETAIL-LINE.
           ADD 1 TO LINE-COUNTER OF RPT1.  *> <<
           MOVE LINE-COUNTER TO W.
           DISPLAY "OK".
           TERMINATE RPT1.
           CLOSE RPT.
           STOP RUN.
