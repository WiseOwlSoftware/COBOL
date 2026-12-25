*>--- conformance-case
*> id: pb1130_report_sum_size_line_overlap
*> rules: [GR-13.18.35.4-3, GR-13.18.54.4-2, GR-13.18.54.4-3,
*>    GR-14.9.21.4-1, GR-14.6.13.1.6-T13.122, 2014-GR-13.18.35.3-3,
*>    2014-GR-13.18.54.3-2, 2014-GR-13.18.54.3-3, 2014-DOC-A.4.10-25, 2014-DOC-A.4.10-22,
*>    2014-GR-14.9.20.3-1, 2014-GR-14.6.12.1.5-T14.97]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.11, A.4.12]
*> source-format: free
*>---
      *> §2023:13.18.54.4 GR3 (§2014:13.18.54.3 GR3): each addition
      *> to a sum counter is an ADD with ON SIZE ERROR, "if a size
      *> error occurs, the EC-REPORT-SUM-SIZE exception condition
      *> is set to exist", so 60 and 60 leave the two digits of
      *> S-CTR at 60, and the second GENERATE raises the condition,
      *> which is fatal. Its procedure transfers control. GR2 and
      *> §2023:14.9.21.4 GR1a: INITIATE sets the counter to zero.
      *> The entry is absent in the first run (13.18.41.4: the
      *> counter is not printed and is not reset to zero), so the 5
      *> is there until the second INITIATE. In the second run the
      *> entry is present: the control footing prints the 7 and the
      *> counter is reset to zero "at the end of the processing of
      *> the report group in which it is printed" (GR2). §2023:13.18.35.4 GR3:
      *> with WS-K = 2 two lines are on line 5,
      *> EC-REPORT-LINE-OVERLAP is set to exist "and the results
      *> are undefined", so the procedure ends the run unit. A
      *> compiler whose INITIATE leaves the counter shows 65, one
      *> that truncates shows 20, and one that prints both lines
      *> ends with NOT REACHED.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       PROGRAM-ID. PB1130SO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRS ASSIGN TO "pb1130s.txt".
           SELECT PRO ASSIGN TO "pb1130o.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRS REPORT IS R-S.
       FD  PRO REPORT IS R-O.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 0.
       01  WS-N    PIC 99    VALUE 60.
       01  LC      PIC Z9.
       REPORT SECTION.
       RD  R-S CONTROL IS FINAL.
       01  DET-S TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-N.
       01  CF-S TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "S=".
           02  S-CTR COLUMN 3 PIC 99 SUM WS-N
               PRESENT WHEN WS-K > 0.
       RD  R-O PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  DET-O TYPE DE.
           02  LINE 5 PRESENT WHEN WS-K > 0.
               03  COLUMN 1 PIC X(2) VALUE "O5".
           02  LINE 5 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "P5".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP " FUNCTION EXCEPTION-STATUS (1:22)
           STOP RUN.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       SZ-P.
           DISPLAY "SUM SIZE " FUNCTION EXCEPTION-STATUS (1:18)
           RESUME AT OVER-P.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT PRS.
           INITIATE R-S.
           MOVE 5 TO WS-N.
           GENERATE DET-S.
           TERMINATE R-S.
           MOVE S-CTR TO LC.
           DISPLAY "ABSENT, NOT RESET=" LC.
           MOVE 1 TO WS-K.
           INITIATE R-S.
           MOVE 7 TO WS-N.
           GENERATE DET-S.
           MOVE S-CTR TO LC.
           DISPLAY "S-CTR=" LC.
           TERMINATE R-S.
           MOVE S-CTR TO LC.
           DISPLAY "PRINTED AND RESET=" LC.
           INITIATE R-S.
           MOVE 60 TO WS-N.
           GENERATE DET-S.
           MOVE S-CTR TO LC.
           DISPLAY "S-CTR=" LC.
           GENERATE DET-S.
           DISPLAY "NOT REACHED".
       OVER-P.
           MOVE S-CTR TO LC.
           DISPLAY "S-CTR=" LC.
           MOVE 2 TO WS-K.
           OPEN OUTPUT PRO.
           INITIATE R-O.
           GENERATE DET-O.
           DISPLAY "NOT REACHED".
           STOP RUN.
