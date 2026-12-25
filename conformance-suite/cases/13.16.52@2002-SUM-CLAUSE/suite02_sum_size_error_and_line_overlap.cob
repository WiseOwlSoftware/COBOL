      *>--- conformance-case
      *> id: suite02_sum_size_error_and_line_overlap
      *> rules: [2002-GR-13.16.33.3-3, 2002-GR-13.16.52.3-2,
      *>    2002-GR-14.8.20.3-1, 2002-GR-13.16.52.3-3,
      *>    2002-GR-13.16.39.3-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.52.3 GR3: each addition to a sum counter is an
      *> ADD with ON SIZE ERROR, so 60 and 60 leave the two digits
      *> of S-CTR at 60 and set its indicator. GR4: an item with a
      *> set indicator raises EC-REPORT-SUM-SIZE when it is
      *> printed. In the first run the entry is absent (13.16.39.3
      *> GR3g: the counter is not printed and is not reset to
      *> zero), so no condition exists. §2002:14.8.20.3 GR1a:
      *> INITIATE zeroes the counter and unsets the indicator. The
      *> second run shows 5 and no condition, and GR2 resets the
      *> printed counter. The third run raises the condition in
      *> TERMINATE, and the procedure transfers control.
      *> §2002:13.16.33.3 GR3: with WS-K = 2 the lines 5 and 3
      *> overlap, EC-REPORT-LINE-OVERLAP is set to exist "and the
      *> results are undefined", so the procedure ends the run
      *> unit. A compiler that truncates shows 20, one whose
      *> INITIATE leaves the counter or the indicator shows 65 or
      *> SUM SIZE in the second run, and one that prints both lines
      *> ends with NOT REACHED.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       PROGRAM-ID. S02SSO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRS ASSIGN TO "s02ssos.txt".
           SELECT PRO ASSIGN TO "s02ssoo.txt".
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
           02  LINE 3 PRESENT WHEN WS-K > 1.
               03  COLUMN 1 PIC X(2) VALUE "O3".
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
           GENERATE DET-S.
           GENERATE DET-S.
           MOVE S-CTR TO LC.
           DISPLAY "S-CTR=" LC.
           TERMINATE R-S.
           MOVE S-CTR TO LC.
           DISPLAY "ABSENT, NOT RESET=" LC.
           MOVE 1 TO WS-K.
           INITIATE R-S.
           MOVE 5 TO WS-N.
           GENERATE DET-S.
           MOVE S-CTR TO LC.
           DISPLAY "S-CTR=" LC.
           TERMINATE R-S.
           MOVE S-CTR TO LC.
           DISPLAY "PRINTED AND RESET=" LC.
           INITIATE R-S.
           MOVE 60 TO WS-N.
           GENERATE DET-S.
           GENERATE DET-S.
           TERMINATE R-S.
           DISPLAY "NOT REACHED".
       OVER-P.
           MOVE 2 TO WS-K.
           OPEN OUTPUT PRO.
           INITIATE R-O.
           GENERATE DET-O.
           DISPLAY "NOT REACHED".
           STOP RUN.
