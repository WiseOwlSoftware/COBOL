*>--- conformance-case
*> id: pb506-report-value-operand-count-ok
*> rules: [SR-13.18.63.3-35, 2014-GR-13.15.3-3,
*>    2014-SR-13.18.63.2-29, 2002-SR-13.16.61.2-26]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
      *> The control of pb506-report-value-operand-count: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C21159E95E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb506n2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-N2.
       REPORT SECTION.
       RD  R-N2 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMNS ARE 1 6 11 PIC X(3) VALUES ARE "AAA" "BBB" "CCC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-N2.
           GENERATE DET.
           TERMINATE R-N2.
           CLOSE PRT.
           DISPLAY "DONE".
           STOP RUN.
