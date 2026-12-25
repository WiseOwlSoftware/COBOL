      *>--- conformance-case
      *> id: pb9611_interleaved_line_absent_from_one_repetition
      *> rules: [2002-GR-13.16.33.3-4, 2014-GR-13.18.35.3-4,
      *>    GR-13.18.35.4-4, 2002-GR-13.16.36.3-12, 2014-GR-13.18.38.3-12,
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

      *> A PRESENT WHEN clause may give another answer in each
      *> repetition (§2023:13.18.38.4 GR11, §2023:13.18.64). D-1 has
      *> the line A and, four lines below it, the line B, twice with
      *> STEP 1; B is present in the first repetition only. So the
      *> group prints A, B and A, and its last line printed, the second
      *> A, stands above B. D-0 prints the lines 4 to 11. D-1 would
      *> have the lines 12, 16 and 13. LAST DETAIL is 15, the limit of
      *> "the report group's last line" (§2023:13.18.57.4 GR8 e), and
      *> line 16 is past it: the page fit test (§2023:13.18.35.4 GR4 c)
      *> fails, and the group begins a page with the lines 4, 8 and 5.
      *> LINE-COUNTER is then 5, "the line number within the page of
      *> the most recent line to have been printed" (GR1), and D-2,
      *> LINE PLUS 1, is on line 6, above B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9611P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9611p.txt".
           SELECT CHK ASSIGN TO "pb9611p.txt".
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
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D-0 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "-".
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 1 VARYING R-O.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
                   04  COLUMN 3 PIC 9 SOURCE R-O.
               03  LINE PLUS 4 PRESENT WHEN R-O = 1.
                   04  COLUMN 1 PIC X VALUE "B".
                   04  COLUMN 3 PIC 9 SOURCE R-O.
       01  D-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           PERFORM 8 TIMES
               GENERATE D-0
           END-PERFORM.
           GENERATE D-1.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE-COUNTER " LC-E.
           GENERATE D-2.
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
