      *>--- conformance-case
      *> id: page_regions_of_each_group_type
      *> rules: [FMT-13.18.39.2, GR-13.18.39.4-2,
      *>    2002-FMT-13.16.37.1, 2002-SR-13.16.37.2-2,
      *>    2002-SR-13.16.37.2-3, 2002-GR-13.16.37.3-2,
      *>    2014-FMT-13.18.39.1, 2014-GR-13.18.39.3-2, GR-13.18.39.4-1,
      *>    2014-GR-13.18.39.3-1, 2002-GR-13.16.37.3-1, SR-13.18.39.3-2, 2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7, GR-13.18.57.4-7, 2002-FMT-13.12.1, 2014-FMT-13.14.1]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.37.3 GR2: the regions of the page, HEADING 2,
      *> FIRST DETAIL 4, LAST CONTROL HEADING 6, LAST DETAIL 8,
      *> FOOTING 10, page limit 12. The program reads the print
      *> file back and shows each line that is not blank; the
      *> characters that end a line or a page are dropped. Column 1
      *> shows LINE-COUNTER, column 4 PAGE-COUNTER, column 6 the
      *> group.
      *> Page 1: the page heading, relative, at 2 (HEADING + 1 -
      *> 1); the control heading, the first body group, at 4; two
      *> details of K = 1 at 5 and 6. K = 2: the footing at 7; the
      *> heading would be at 8, past 6, so a page advance: the page
      *> footing at 11 (FOOTING + 1).
      *> Page 2: heading 2, control heading 4, details 5 to 8; the
      *> fifth would be at 9, past 8: page footing at 11.
      *> Page 3: heading 2, the detail at 4, the control footing of
      *> TERMINATE at 5 and the page footing at 11.
      *> S has the page width alone, so (§2002:13.16.37.3 GR2a)
      *> "the report consists of a single page of indefinite
      *> length", so its three lines, 200 apart, reach 600 on page
      *> 1. W has the line limit alone: lines 1, 5 and 9, and then
      *> 13 is past 10: line 1 of page 2.
      *> Fails if a phrase is not read, if a control heading or a
      *> detail runs into the region below its own, or if S is
      *> divided into pages.
      *> §2023:13.18.39.2: S has PAGE with the columns alone, W PAGE and
      *> an integer with no other word, R the rest of the format.
      *> §2023:13.18.39.4 GR2 keeps the rule. Fails if a group is
      *> printed outside its region.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGREGN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PGREGN.TXT".
           SELECT PRS ASSIGN TO "PGREGNS.TXT".
           SELECT PRW ASSIGN TO "PGREGNW.TXT".
           SELECT CHK ASSIGN TO "PGREGN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  PRS REPORT IS S.
       FD  PRW REPORT IS W.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K       PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS K
           PAGE LIMITS ARE 12 LINES 20 COLS HEADING IS 2
           FIRST DE IS 4 LAST CH IS 6 LAST DETAIL IS 8
           FOOTING IS 10.
       01  TYPE PAGE HEADING.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF R.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER OF R.
               05  COLUMN 6 PIC XX VALUE "PH".
       01  TYPE CONTROL HEADING K.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF R.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER OF R.
               05  COLUMN 6 PIC XX VALUE "CH".
       01  D TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF R.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER OF R.
               05  COLUMN 6 PIC XX VALUE "DE".
       01  TYPE CONTROL FOOTING K.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF R.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER OF R.
               05  COLUMN 6 PIC XX VALUE "CF".
       01  TYPE PAGE FOOTING.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER OF R.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER OF R.
               05  COLUMN 6 PIC XX VALUE "PF".
       RD  S PAGE 20 COLUMNS.
       01  SDET TYPE DETAIL.
           03  LINE PLUS 200.
               05  COLUMN 1 PIC X VALUE "S".
       RD  W PAGE 10.
       01  WDET TYPE DETAIL.
           03  LINE PLUS 4.
               05  COLUMN 1 PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE D.
       GENERATE D.
       MOVE 2 TO K.
       PERFORM 5 TIMES
           GENERATE D
       END-PERFORM.
           TERMINATE R.
           CLOSE PRT.
           OPEN OUTPUT PRS PRW.
           INITIATE S W.
           PERFORM 3 TIMES
               GENERATE SDET
           END-PERFORM.
           IF LINE-COUNTER OF S = 600 AND PAGE-COUNTER OF S = 1
               DISPLAY "S ON LINE 600 OF PAGE 1"
           ELSE
               DISPLAY "S DIVIDED INTO PAGES"
           END-IF.
           PERFORM 4 TIMES
               GENERATE WDET
           END-PERFORM.
           IF LINE-COUNTER OF W = 1 AND PAGE-COUNTER OF W = 2
               DISPLAY "W ON LINE 1 OF PAGE 2"
           ELSE
               DISPLAY "W ELSEWHERE"
           END-IF.
           TERMINATE S W.
           CLOSE PRS PRW.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           STOP RUN.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 8
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
