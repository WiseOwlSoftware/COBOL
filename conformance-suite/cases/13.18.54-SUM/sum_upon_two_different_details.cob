      *>--- conformance-case
      *> id: sum_upon_two_different_details
      *> rules: [2002-GR-13.16.52.3-7, 2014-GR-13.18.54.3-7,
      *>    GR-13.18.54.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.54.4 GR7 c) 2: "If an UPON phrase is specified, whenever
      *> any GENERATE statement is executed for a detail referenced by the
      *> UPON phrase".
      *> The phrase names DL-A and DL-B. WS-AMT is 1 at the GENERATE of
      *> DL-A, 2 at that of DL-B and 4 at that of DL-C: 1 after the first,
      *> 1 + 2 = 3 after the second, and still 3 after the third. Fails if
      *> one operand of the phrase alone is served, or every detail.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "SUMUPTWO.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9.
       01  TOT-E PIC Z9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL.
       01  DL-A TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 SOURCE IS WS-AMT.
       01  DL-B TYPE DE LINE PLUS 1.
           03  COLUMN 3 PIC 9 SOURCE IS WS-AMT.
       01  DL-C TYPE DE LINE PLUS 1.
           03  COLUMN 5 PIC 9 SOURCE IS WS-AMT.
       01  TYPE CF FINAL LINE PLUS 1.
           03  TOT COLUMN 1 PIC 99 SUM WS-AMT UPON DL-A DL-B.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT
           INITIATE R1
           MOVE 1 TO WS-AMT
           GENERATE DL-A
           MOVE TOT TO TOT-E
           DISPLAY "AFTER DL-A " TOT-E
           MOVE 2 TO WS-AMT
           GENERATE DL-B
           MOVE TOT TO TOT-E
           DISPLAY "AFTER DL-B " TOT-E
           MOVE 4 TO WS-AMT
           GENERATE DL-C
           MOVE TOT TO TOT-E
           DISPLAY "AFTER DL-C " TOT-E
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
