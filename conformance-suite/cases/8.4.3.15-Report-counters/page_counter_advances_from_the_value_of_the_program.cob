      *>--- conformance-case
      *> id: page_counter_advances_from_the_value_of_the_program
      *> rules: [GR-8.4.3.15.4-2, 2014-GR-8.4.2.15.3-2,
      *>    2002-GR-8.4.2.14.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.15.4 GR2 (§2014:8.4.2.15.3 GR2,
      *> §2002:8.4.2.14.3 GR2): "its value is updated by 1 during
      *> each page advance".
      *> A page has its heading on line 1 and three detail lines.
      *> The program stores 5 in PAGE-COUNTER on the first page. The
      *> fourth GENERATE statement advances the page: 5 + 1 is 6.
      *> The seventh advances it again: 7. The USE procedure shows
      *> the counter when the page heading is presented.
      *> Fails if the report writer counts the pages in an item of
      *> its own and stores that count (2 and 3) in PAGE-COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m108rp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  P PIC Z9.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 6 LINES HEADING 1
               FIRST DETAIL 2 LAST DETAIL 4 FOOTING 5.
       01  HDG TYPE IS PAGE HEADING LINE 1.
           02  COLUMN 1 PIC Z9 SOURCE IS PAGE-COUNTER.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HDG-S SECTION.
           USE BEFORE REPORTING HDG.
       HDG-P.
           MOVE PAGE-COUNTER TO P.
           DISPLAY "HEADING " P.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           GENERATE DET.
           PERFORM SHOW-P.
           MOVE 5 TO PAGE-COUNTER.
           GENERATE DET.
           GENERATE DET.
           PERFORM SHOW-P.
           GENERATE DET.
           PERFORM SHOW-P.
           GENERATE DET.
           GENERATE DET.
           PERFORM SHOW-P.
           GENERATE DET.
           PERFORM SHOW-P.
           TERMINATE RPT.
           CLOSE PRT.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO P.
           DISPLAY "PAGE    " P.
