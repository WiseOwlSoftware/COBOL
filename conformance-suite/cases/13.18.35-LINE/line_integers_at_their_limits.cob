      *>--- conformance-case
      *> id: line_integers_at_their_limits
      *> rules: [2002-SR-13.16.33.2-3, 2014-SR-13.18.35.2-3,
      *>    SR-13.18.35.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR3 (§2002:13.16.33.2 SR3, §2014:13.18.35.2
      *> SR3): "Neither integer-1 nor integer-2 shall exceed the page
      *> limit, or 9999 if the report is not divided into pages." The
      *> integers here are equal to their limits, so all are legal. R-P
      *> has 20 lines: the detail has LINE PLUS 20 and stands on the
      *> first detail line, 4, as the first body group of the page; the
      *> page footing has LINE 20. R-U has no pages: LINE PLUS 9999 is
      *> line 9999.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINELIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRP ASSIGN TO "linelimp.txt".
           SELECT PRU ASSIGN TO "linelimu.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRP REPORT IS R-P.
       FD  PRU REPORT IS R-U.
       WORKING-STORAGE SECTION.
       01  LC-E PIC ZZZ9.
       REPORT SECTION.
       RD  R-P PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  DE-P TYPE DE LINE PLUS 20.
           02  COLUMN 1 PIC X VALUE "D".
       01  PF-P TYPE PF LINE 20.
           02  COLUMN 1 PIC X VALUE "F".
       RD  R-U.
       01  DE-U TYPE DE LINE PLUS 9999.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRP PRU
           INITIATE R-P R-U
           GENERATE DE-P
           MOVE LINE-COUNTER OF R-P TO LC-E
           DISPLAY "PAGED DETAIL " LC-E
           GENERATE DE-U
           MOVE LINE-COUNTER OF R-U TO LC-E
           DISPLAY "UNPAGED DETAIL " LC-E
           TERMINATE R-P R-U
           MOVE LINE-COUNTER OF R-P TO LC-E
           DISPLAY "PAGE FOOTING " LC-E
           CLOSE PRP PRU
           STOP RUN.
