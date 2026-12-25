      *>--- conformance-case
      *> id: type-detail-at-its-limit-below-two-or-page-headings
      *> rules: [GR-13.18.57.4-7, 2014-GR-13.18.57.3-7,
      *>    2002-GR-13.16.55.3-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of
      *> type-detail-above-its-limit-below-two-or-page-headings: the
      *> detail stands on its upper limit, line 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYDETA2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYDETA2C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  J PIC 9 VALUE 1.
       01  K PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROLS ARE J K PAGE LIMIT IS 8 LINES
           HEADING 1 FIRST DETAIL 2.
       01  TYPE CONTROL HEADING J OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "J".
       01  TYPE CONTROL HEADING K OR PAGE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "K".
       01  D1 TYPE DETAIL LINE 4.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
