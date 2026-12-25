      *>--- conformance-case
      *> id: sum-upon-second-name-not-a-detail
      *> rules: [SR-13.18.54.3-7, 2014-SR-13.18.54.2-7,
      *>    2002-SR-13.16.52.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sum-upon-second-name-not-a-detail-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.3 SR7 (§2014:13.18.54.2 SR7, §2002:13.16.52.2
      *> SR6): "Data-name-2 shall be the name of a detail." The UPON
      *> phrase names the detail DET-A first and then CFT, a control
      *> footing. A compiler that checks the first name only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UPON2ND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "upon2nd.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 11.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL PAGE LIMIT IS 20 LINES.
       01  DET-A TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "A=".
       01  DET-B TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "B=".
       01  CFT TYPE CF FINAL LINE PLUS 1.
<<         02  COLUMN 7 PIC 9(4) SUM WS-A UPON DET-A CFT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
