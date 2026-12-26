      *>--- conformance-case
      *> id: pb9610_groups_of_lines_overlap
      *> rules: [2002-GR-13.16.33.3-3, 2014-GR-13.18.35.3-3,
      *>    GR-13.18.35.4-3, 2002-GR-14.5.12.1.5-T14.86,
      *>    2014-GR-14.6.12.1.5-T14.97, GR-14.6.13.1.6-T13.122,
      *>    2014-GR-13.18.41.3-3, GR-13.18.41.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR3 (§2002:13.16.33.3 GR3, §2014:13.18.35.3
      *> GR3): "no lines or groups of lines overlap each other". Each
      *> of the two entries is a group of two lines and has its own
      *> PRESENT WHEN clause: lines 5 and 6, and lines 6 and 7. With
      *> one group present, nothing overlaps, the detail is printed and
      *> LINE-COUNTER is that of its last line. With both present the
      *> groups have line 6 in common, so EC-REPORT-LINE-OVERLAP is set
      *> to exist "and the results are undefined": the procedure ends
      *> the run unit. An absolute first line is not below
      *> LINE-COUNTER, so each GENERATE begins a page.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9610G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9610g.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC 9 VALUE 1.
       01  WS-B PIC 9 VALUE 0.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE.
           02  PRESENT WHEN WS-A = 1.
               03  LINE 5.
                   04  COLUMN 1 PIC X(2) VALUE "A5".
               03  LINE 6.
                   04  COLUMN 1 PIC X(2) VALUE "A6".
           02  PRESENT WHEN WS-B = 1.
               03  LINE 6.
                   04  COLUMN 1 PIC X(2) VALUE "B6".
               03  LINE 7.
                   04  COLUMN 1 PIC X(2) VALUE "B7".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP " FUNCTION EXCEPTION-STATUS (1:22)
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DE-1
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "FIRST GROUP " LC-E
           MOVE 0 TO WS-A
           MOVE 1 TO WS-B
           GENERATE DE-1
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "SECOND GROUP " LC-E
           MOVE 1 TO WS-A
           GENERATE DE-1
           DISPLAY "NOT REACHED"
           STOP RUN.
