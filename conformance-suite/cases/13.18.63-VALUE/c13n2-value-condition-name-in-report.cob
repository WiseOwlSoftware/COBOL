      *>--- conformance-case
      *> id: c13n2-value-condition-name-in-report
      *> rules: [SR-13.18.63.3-30, 2014-SR-13.18.63.2-25,
      *>    2002-SR-13.16.61.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13n2-value-condition-name-in-report-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR30: "Condition-name and content-validation
      *> formats shall not be specified in the report section."
      *> (§2002:13.16.61.2 SR22 and §2014:13.18.63.2 SR25 say the same.)
      *> This leg: a condition-name entry under a report item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E8305190.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13n2cn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DT TYPE DETAIL.
           05 LINE 1 COLUMN 1 PIC 9 SOURCE W.
<<             88 W-OK VALUE 3.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
