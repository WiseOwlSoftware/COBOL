      *>--- conformance-case
      *> id: page_heading_of_two_lines_line_counter_85
      *> rules: [1985-GR-XIII.3.10.7-4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.7 GR4a: "The final LINE-COUNTER setting is
      *> the line number on which the final print line of the page
      *> heading report group was presented." The page heading has two
      *> print lines, 2 and 4. The USE procedure of the detail runs
      *> after the page heading is presented and before the detail is,
      *> so it shows 4. Fails if LINE-COUNTER is left at the first
      *> line of the heading (2) or set by the FIRST DETAIL phrase (5
      *> or 6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PHTWOLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PHTWOLN.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 6
           LAST DETAIL 8 FOOTING 9.
       01  PHG TYPE PH.
           02  LINE 2.
               03  COLUMN 1 PIC X(2) VALUE "P1".
           02  LINE 4.
               03  COLUMN 1 PIC X(2) VALUE "P2".
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "AFTER PH " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
