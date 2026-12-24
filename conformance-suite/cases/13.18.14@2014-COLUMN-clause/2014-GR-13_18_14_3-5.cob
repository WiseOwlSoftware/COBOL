      *>--- conformance-case
      *> id: 2014-GR-13_18_14_3-5
      *> rules: [2014-GR-13.18.14.3-5]
      *> accept: [2014]
      *> requires: [2014-A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.14.3 GR5 (COLUMN clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r11 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A line that ends in the last column does not exceed the page
      *> width; one column more does.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPORTPAGEWIDTHEXACT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pgwex.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 W-ON PIC X VALUE "Y".
       01 W-TWO PIC X VALUE "N".
       REPORT SECTION.
       RD R-1 PAGE LIMIT IS 10 LINES 8 COLUMNS.
       01 DT TYPE DE LINE PLUS 1.
          03 COLUMN PLUS 1 PIC X(4) VALUE "ABCD"
             PRESENT WHEN W-ON = "Y".
          03 COLUMN PLUS 1 PIC X(4) VALUE "EFGH"
             PRESENT WHEN W-ON = "Y".
          03 COLUMN PLUS 1 PIC X VALUE "I"
             PRESENT WHEN W-TWO = "Y".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R-1
           GENERATE DT
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NONE AT THE WIDTH"
           ELSE
              DISPLAY "RAISED AT THE WIDTH"
           END-IF
           MOVE "Y" TO W-TWO
           GENERATE DT
           DISPLAY FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           TERMINATE R-1
           CLOSE PRT
           STOP RUN.
