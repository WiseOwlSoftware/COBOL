      *>--- conformance-case
      *> id: pb5495_group_indicate_only_line
      *> rules: [GR-13.18.28.4-1, 2014-GR-13.18.28.3-1, 2002-GR-13.16.26.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> A LINE that holds one GROUP INDICATE entry takes no line at the
      *> GENERATEs that do not indicate it (kb/Work PB5495).
      *> "The GROUP INDICATE clause has the same effect as a PRESENT WHEN
      *> clause where the associated condition is true only on the first
      *> occasion that a GENERATE is issued for the current detail group"
      *> after INITIATE, a page advance or a control break
      *> (§2023:13.18.28.4 GR1), and with a false condition "the effect on
      *> processing is as though the entry were omitted from the
      *> description of the report group" (§2023:13.18.41.4 GR2 b): no LINE
      *> clause, no line. The first GENERATE prints lines 2 and 3, each
      *> later one one line: LINE-COUNTER 3, 4, 5. At COBOL-85 the line
      *> stays (pb5495_group_indicate_only_line_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GILINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "giline.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  E-LC  PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 15.
       01  DA TYPE IS DETAIL.
           05  LINE PLUS 1 COLUMN 1 PIC X VALUE "G" GROUP INDICATE.
           05  LINE PLUS 1 COLUMN 3 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           PERFORM 3 TIMES
               GENERATE DA
               MOVE LINE-COUNTER TO E-LC
               DISPLAY "LINE " E-LC
           END-PERFORM
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
