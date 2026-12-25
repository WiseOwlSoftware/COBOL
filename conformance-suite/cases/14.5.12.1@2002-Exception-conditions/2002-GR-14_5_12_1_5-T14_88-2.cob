      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_88-2
      *> rules: [2002-GR-14.5.12.1.5-T14.88, 2014-GR-14.6.12.1.5-T14.99,
      *>    GR-14.6.13.1.6-T13.124, GR-13.18.35.4-2,
      *>    2014-GR-13.18.35.3-2, 2002-GR-13.16.33.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14: EC-REPORT-PAGE-LIMIT.
      *> §2002:13.16.33.3 GR2: a report group that does not fit on one
      *> page sets it to exist "and the results are undefined", so the
      *> procedure for it ends the run unit. The group has four lines
      *> and the page three. A compiler that does not know the name, or
      *> splits the group between two pages, prints something else.
      *> DET3 has three lines, so it ends exactly at the page limit and
      *> raises nothing: THREE LINES FIT comes first. A compiler that
      *> asks for a line to spare runs the procedure before it.
       >>TURN EC-REPORT-PAGE-LIMIT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPGL88.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPGL88.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS RPT.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 3 LINES.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "A".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "B".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "C".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "D".
       01  DET3 TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "E".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "F".
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(1) VALUE "G".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-LIMIT.
       D1-P.
           IF FUNCTION EXCEPTION-STATUS = "EC-REPORT-PAGE-LIMIT"
               DISPLAY "DECL PAGE-LIMIT"
           ELSE
               DISPLAY "DECL OTHER"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET3
           DISPLAY "THREE LINES FIT"
           GENERATE DET
           DISPLAY "NOT REACHED"
           TERMINATE RPT
           CLOSE RPT-FILE
           STOP RUN.
