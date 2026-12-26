      *>--- conformance-case
      *> id: first_body_group_after_a_second_initiate
      *> rules: [GR-13.18.35.4-4, 2014-GR-13.18.35.3-4,
      *>    2002-GR-13.16.33.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR4 (§2014:13.18.35.3 GR4, §2002:13.16.33.3
      *> GR4): the page fit test is made for a body group "other than
      *> the chronologically first body group since the execution of an
      *> INITIATE statement for the report", and a first LINE clause
      *> with NEXT PAGE makes it unsuccessful.
      *> D1 is on LINE 4 ON NEXT PAGE. After each INITIATE the first
      *> GENERATE has no page fit test, so it prints on line 4 of page
      *> 1, and the second one advances to page 2.
      *> Fails if only the first INITIATE gives a first body group: the
      *> third GENERATE prints on page 2 and the fourth on page 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTREINI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "RPTREINI.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-P PIC Z9.
       01  W-L PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D1 TYPE DETAIL LINE 4 ON NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           PERFORM PRINT-P 2 TIMES
           TERMINATE R1
           DISPLAY "INITIATED AGAIN"
           INITIATE R1
           PERFORM PRINT-P 2 TIMES
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
       PRINT-P.
           GENERATE D1
           MOVE PAGE-COUNTER TO W-P
           MOVE LINE-COUNTER TO W-L
           DISPLAY "PAGE" W-P " LINE" W-L.
