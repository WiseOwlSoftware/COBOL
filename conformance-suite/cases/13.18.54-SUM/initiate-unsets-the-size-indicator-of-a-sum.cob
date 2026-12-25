      *>--- conformance-case
      *> id: initiate-unsets-the-size-indicator-of-a-sum
      *> rules: [2014-GR-13.18.54.3-2, GR-13.18.54.4-2]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:13.18.54.3 GR2 (§2023:13.18.54.4 GR2): "The sum counter
      *> is set to zero and its associated size error indicator is
      *> unset when the INITIATE statement for the current report is
      *> executed."
      *> The two digits of S-CTR do not hold 60 + 60: the second
      *> GENERATE sets EC-REPORT-SUM-SIZE (GR3), and execution goes on
      *> with the next statement. The footing of the first run has the
      *> item absent (GR10: "the corresponding sum counter is not
      *> printed and is not reset"), so this TERMINATE does not unset
      *> the indicator.
      *> After the second INITIATE the counter is 0, then 5. TERMINATE
      *> prints it and no condition exists (GR4 sets it to exist when
      *> an item with a set indicator is printed): one line SUM SIZE in
      *> all. The printed counter is reset to 0.
       >>TURN EC-REPORT-SUM-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INISIZE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRS ASSIGN TO "inisize.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRS REPORT IS R-S.
       WORKING-STORAGE SECTION.
       01  WS-SW   PIC 9     VALUE 0.
       01  WS-N    PIC 99    VALUE 60.
       01  W-E     PIC Z9.
       REPORT SECTION.
       RD  R-S CONTROL IS FINAL.
       01  DET-S TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-N.
       01  CF-S TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "S=".
           02  S-CTR COLUMN 3 PIC 99 SUM WS-N
               PRESENT WHEN WS-SW = 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-SUM-SIZE.
       SZ-P.
           DISPLAY "SUM SIZE".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRS.
           INITIATE R-S.
           DISPLAY "GENERATE 60".
           GENERATE DET-S.
           DISPLAY "GENERATE 60".
           GENERATE DET-S.
           DISPLAY "TERMINATE".
           TERMINATE R-S.
           MOVE 1 TO WS-SW.
           INITIATE R-S.
           MOVE S-CTR TO W-E.
           DISPLAY "INITIATE, COUNTER" W-E.
           MOVE 5 TO WS-N.
           GENERATE DET-S.
           MOVE S-CTR TO W-E.
           DISPLAY "GENERATE 5, COUNTER" W-E.
           TERMINATE R-S.
           MOVE S-CTR TO W-E.
           DISPLAY "TERMINATE, COUNTER" W-E.
           CLOSE PRS.
           STOP RUN.
