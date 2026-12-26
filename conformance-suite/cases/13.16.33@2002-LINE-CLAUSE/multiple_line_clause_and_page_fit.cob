      *>--- conformance-case
      *> id: multiple_line_clause_and_page_fit
      *> rules: [2002-SR-13.16.33.2-1, 2002-GR-13.16.33.3-2,
      *>    2002-GR-13.16.33.3-9, 2002-FMT-13.16.33.1,
      *>    2002-GR-13.16.33.3-7, 2014-SR-13.18.35.2-1,
      *>    SR-13.18.35.3-1, 2014-GR-13.18.35.3-2, GR-13.18.35.4-2,
      *>    2014-GR-13.18.35.3-9, GR-13.18.35.4-9,
      *>    2014-GR-13.18.35.3-7, GR-13.18.35.4-7,
      *>    2002-SR-13.16.33.2-10, 2014-SR-13.18.35.2-10,
      *>    SR-13.18.35.3-10, 2002-SR-13.16.33.2-2,
      *>    SR-13.18.35.3-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3: where a report group's lines are
      *> printed. The program reads the print file back and shows
      *> each line that is not blank; the characters that end a
      *> line or a page are dropped. Column 1 shows LINE-COUNTER,
      *> column 4 PAGE-COUNTER, column 6 the group.
      *> A (GR9): LINES PLUS 1 PLUS 3 + 2 is a repetition at
      *> unequal intervals: the first body group begins at FIRST
      *> DETAIL 3 (GR5b3), so 3, 6 and 8. PLUS and + are synonyms
      *> (SR1).
      *> B: LINES 12 14 + 3: the absolute operands and then the
      *> relative one: 12, 14, 17.
      *> C has three relative lines. After B the trial sum is 17 +
      *> 3 = 20, no more than the lower limit 20 (GR4c): 18, 19, 20
      *> on page 1. The next C would end at 23, so none of its
      *> lines is on page 1 (GR2: "A report group shall never be
      *> split between two pages"): 3, 4, 5 on page 2.
      *> Fails if a multiple LINE clause prints one line or equal
      *> intervals, or if part of C is printed on page 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINMUL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "LINMUL.TXT".
           SELECT CHK ASSIGN TO "LINMUL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-X     PIC X     VALUE "C".
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  DA TYPE DETAIL.
           03  LINES ARE PLUS 1 PLUS 3 + 2.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X VALUE "A".
       01  DB TYPE DETAIL.
           03  LINES ARE 12 14 + 3.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X VALUE "B".
       01  DC TYPE DETAIL.
           03  LINE PLUS 1 OCCURS 3 TIMES.
               05  COLUMN 1 PIC 99 SOURCE LINE-COUNTER.
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC X SOURCE W-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
       GENERATE DA.
       GENERATE DB.
       GENERATE DC.
       GENERATE DC.
           TERMINATE R.
           CLOSE PRT.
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
