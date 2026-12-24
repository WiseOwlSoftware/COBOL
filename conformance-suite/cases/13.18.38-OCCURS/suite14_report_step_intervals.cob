      *>--- conformance-case
      *> id: suite14_report_step_intervals
      *> rules: [GR-13.18.38.4-12, 2014-GR-13.18.38.3-12,
      *>    2002-GR-13.16.36.3-12, SR-13.18.38.3-26,
      *>    2014-SR-13.18.38.2-26, 2002-SR-13.16.36.2-23]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR12: "The STEP phrase, if specified, defines
      *> the vertical or horizontal interval between successive
      *> occurrences of the associated report item after the first
      *> occurrence". LINE-COUNTER holds the line of the last line
      *> printed, so it shows the vertical intervals (c, d, and the
      *> last sentence) without reading the report file. The horizontal
      *> ones (a, b) are only accepted here: no item of a program holds
      *> a column.
      *> §2014:13.18.38.2 SR26: "The value of integer-3 shall be
      *> sufficient to prevent the overlapping of any line (in the case
      *> of vertical repetition) or column (in the case of horizontal
      *> repetition) of any two consecutive repetitions of the
      *> associated report item." DA and DC have the smallest STEP that
      *> does so.
      *> DA: one line, line 1; its columns 1 to 9 and 20 to 35 are
      *> filled without an overlap (STEP 3 for a three-column item,
      *> STEP 8 for a group of two four-column items).
      *> DB (c): LINE PLUS 2, two more occurrences 3 lines apart: 1 + 2
      *> + 3 + 3 = 9. Without STEP it would be 7.
      *> DC (d): a group of two lines, STEP 2: lines 10, 11, 12, 13.
      *> DD (d): the same group, STEP 4: lines 14, 15, 18, 19. Without
      *> STEP it would be 17.
      *> DE (no STEP): LINE PLUS 2 three times, "defined by the
      *> relative LINE or COLUMN numbers": 19 + 6 = 25.
      *> DF (no STEP, a group of LINE PLUS 1 and LINE PLUS 2, twice):
      *> 25 + 3 + 3 = 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14STEPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "s14stepi.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-ED PIC ZZ9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 60.
       01  DA TYPE IS DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(3) VALUE "ABC"
                   OCCURS 3 TIMES STEP 3.
               05  OCCURS 2 TIMES STEP 8.
                   07  COLUMN 20 PIC X(4) VALUE "DDDD".
                   07  COLUMN 24 PIC X(4) VALUE "EEEE".
       01  DB TYPE IS DETAIL.
           03  LINE PLUS 2 OCCURS 3 TIMES STEP 3.
               05  COLUMN 1 PIC X VALUE "F".
       01  DC TYPE IS DETAIL.
           02  OCCURS 2 TIMES STEP 2.
               03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "G".
               03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "H".
       01  DD TYPE IS DETAIL.
           02  OCCURS 2 TIMES STEP 4.
               03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "I".
               03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "J".
       01  DE1 TYPE IS DETAIL.
           03  LINE PLUS 2 OCCURS 3 TIMES.
               05  COLUMN 1 PIC X VALUE "K".
       01  DF TYPE IS DETAIL.
           02  OCCURS 2 TIMES.
               03  LINE PLUS 1.
                   05  COLUMN 1 PIC X VALUE "L".
               03  LINE PLUS 2.
                   05  COLUMN 1 PIC X VALUE "M".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DA
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DA" W-ED
           GENERATE DB
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DB" W-ED
           GENERATE DC
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DC" W-ED
           GENERATE DD
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DD" W-ED
           GENERATE DE1
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DE" W-ED
           GENERATE DF
           MOVE LINE-COUNTER TO W-ED
           DISPLAY "DF" W-ED
           TERMINATE R1
           CLOSE PRT
           STOP RUN.
