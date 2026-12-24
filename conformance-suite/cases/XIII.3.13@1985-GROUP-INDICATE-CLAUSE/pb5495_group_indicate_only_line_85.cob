      *>--- conformance-case
      *> id: pb5495_group_indicate_only_line_85
      *> rules: [1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> A LINE that holds one GROUP INDICATE entry keeps its line at the
      *> GENERATEs that do not indicate it (kb/Work PB5495).
      *> The clause "causes the SOURCE or VALUE clause to be ignored and
      *> spaces supplied" (§1985:XIII.3.13.4 GR1). The entry and its LINE
      *> clause stay, so each GENERATE takes two lines: LINE-COUNTER 3, 5,
      *> 7. From COBOL-2002 the entry is omitted with its line
      *> (pb5495_group_indicate_only_line).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GILINE85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "giline85.rpt".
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
