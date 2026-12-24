      *>--- conformance-case
      *> id: report_group_placed_whole
      *> rules: [GR-13.8.5-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.8.5 p1 (GR-13.8.5-p1): "A report
      *> group is a block of zero, one, or more report lines that is
      *> treated, both logically and visually, as a single unit."
      *> A group with no entries or no LINE prints nothing; a two-line
      *> group that does not fit on the page moves whole to the next
      *> one. A group split across pages changes the line and page
      *> numbers.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGBLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RGBLOCK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 99 VALUE 7.
       01  WS-L PIC Z9.
       01  WS-P PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 5 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 5.
       01  DET-0 TYPE DETAIL.
       01  DET-U TYPE DETAIL.
           05 U-ITEM PIC 99 SOURCE WS-A.
       01  DET-2 TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "ONE".
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R1
           GENERATE DET-0
           PERFORM SHOW
           GENERATE DET-U
           PERFORM SHOW
           GENERATE DET-2
           PERFORM SHOW
           GENERATE DET-2
           PERFORM SHOW
           GENERATE DET-2
           PERFORM SHOW
           TERMINATE R1
           CLOSE RPT
           STOP RUN.
       SHOW.
           MOVE LINE-COUNTER TO WS-L
           MOVE PAGE-COUNTER TO WS-P
           DISPLAY "L=" WS-L " P=" WS-P.
