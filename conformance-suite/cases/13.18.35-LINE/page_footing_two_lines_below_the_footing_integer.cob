      *>--- conformance-case
      *> id: page_footing_two_lines_below_the_footing_integer
      *> rules: [GR-13.18.35.4-5, 2014-GR-13.18.35.3-5,
      *>    2002-GR-13.16.33.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR5 b) 4 (§2014:13.18.35.3 GR5,
      *> §2002:13.16.33.3 GR5): "If the report group is a page footing,
      *> the line number is given by (FOOTING integer + integer-2)."
      *> FOOTING is 9 and the page footing has LINE PLUS 2, so its line
      *> is 11. The detail is on line 3, the FIRST DETAIL integer.
      *> TERMINATE prints the page footing, nothing is printed after
      *> it, and LINE-COUNTER holds its line number.
      *> Fails if the page footing starts on the line after the
      *> FOOTING integer, 10, or if integer-2 is added to the line of
      *> the detail, 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTPFP2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "RPTPFP2.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-L PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE PAGE FOOTING LINE PLUS 2.
           03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           MOVE LINE-COUNTER TO W-L
           DISPLAY "DETAIL ON LINE " W-L
           TERMINATE R1
           MOVE LINE-COUNTER TO W-L
           DISPLAY "PAGE FOOTING ON LINE " W-L
           CLOSE PRT
           STOP RUN.
