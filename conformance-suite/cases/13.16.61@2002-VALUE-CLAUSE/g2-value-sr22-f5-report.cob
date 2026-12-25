      *>--- conformance-case
      *> id: g2-value-sr22-f5-report
      *> rules: [SR-13.18.63.3-30, SR-13.18.63.3-36,
      *>    2014-SR-13.18.63.2-25, 2002-SR-13.16.61.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-value-sr22-f5-report-ok
      *> requires: [A.4.11, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR30: "Condition-name and content-validation
      *> formats shall not be specified in the report section."
      *> (§2002:13.16.61.2 SR22 and §2014:13.18.63.2 SR25 say the same.)
      *> This leg: a content-validation entry under a report item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2V22A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2v22a.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DT TYPE DETAIL.
           05 LINE 1 COLUMN 1 PIC 9 SOURCE W.
<<            88 W-OK VALUES 1 THRU 5 ARE VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
