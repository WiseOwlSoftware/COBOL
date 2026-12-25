      *>--- conformance-case
      *> id: pb9611_interleaved_lines_with_sum_and_group_indicate
      *> rules: [2002-SR-13.16.36.2-23, 2014-SR-13.18.38.2-26,
      *>    SR-13.18.38.3-26, 2002-GR-13.16.36.3-12, 2014-GR-13.18.38.3-12,
      *>    GR-13.18.38.4-12]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: that the lines of two repetitions may interleave
      *>   rests on what we decided an overlap is (docs/conformance,
      *>   kb/Work PB9610): two lines that have one line number, and
      *>   not a line in the space between the lines of another
      *>   repetition.

      *> The clauses of an entry "have the same effect on each
      *> repetition as they would on a single data item without the
      *> OCCURS clause" (§2023:13.18.38.4 GR11), whatever the order of
      *> the lines. D-1 has the lines A and B, two lines apart, twice
      *> with STEP 1. The item "GI" of A has a GROUP INDICATE clause,
      *> so the first GENERATE prints it in both repetitions and the
      *> second in neither. The control footing has the same
      *> arrangement: the line of the sum of WS-N, 3 + 4, and the line
      *> of its double, the sum of WS-M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9611S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9611s.txt".
           SELECT CHK ASSIGN TO "pb9611s.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LN-E PIC Z9.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-N PIC 9 VALUE 3.
       01  WS-M PIC 9 VALUE 6.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 1.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
                   04  COLUMN 3 PIC XX VALUE "GI" GROUP INDICATE.
                   04  COLUMN 6 PIC 9 SOURCE WS-N.
               03  LINE PLUS 2.
                   04  COLUMN 1 PIC X VALUE "B".
                   04  COLUMN 6 PIC 9 SOURCE WS-M.
       01  TYPE CF FINAL.
           02  OCCURS 2 TIMES STEP 1.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "N".
                   04  COLUMN 5 PIC Z9 SUM WS-N.
               03  LINE PLUS 2.
                   04  COLUMN 1 PIC X VALUE "M".
                   04  COLUMN 5 PIC Z9 SUM WS-M.
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D-1.
           MOVE 4 TO WS-N.
           MOVE 8 TO WS-M.
           GENERATE D-1.
           TERMINATE R-1.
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
           EVALUATE CHK-REC
               WHEN SYM-LF
                   PERFORM SHOW-LINE
               WHEN SYM-FF
                   PERFORM SHOW-LINE
                   MOVE 0 TO WS-LN
                   DISPLAY "NEW PAGE"
               WHEN SYM-CR
                   MOVE 0 TO WS-I
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF CHK-REC NOT = SPACE
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           IF WS-LINE NOT = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY WS-LN-E " [" WS-LINE(1:8) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
