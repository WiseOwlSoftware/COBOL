      *>--- conformance-case
      *> id: pb9611_interleaved_repetitions_of_relative_lines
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

      *> §2023:13.18.38.3 SR26 (§2014:13.18.38.2 SR26, §2002:13.16.36.2
      *> SR23): integer-3 "shall be sufficient to prevent the
      *> overlapping of any line (in the case of vertical repetition)".
      *> §2023:13.18.38.4 GR12 d: "report lines in successive
      *> occurrences are positioned integer-3 lines vertically beneath
      *> the line they occupy in the preceding occurrence." D-1 has the
      *> lines A and B, B three lines below A, twice with STEP 1. The
      *> first body group of a page stands on FIRST DETAIL, 4: the
      *> first repetition has the lines 4 and 7, the second the lines 5
      *> and 8, and no two are the same. Each line shows its
      *> LINE-COUNTER, and LINE-COUNTER is 8 after the group, its last
      *> line printed. D-2 follows on 9. The second D-1 has the lines
      *> 10, 13, 11 and 14. The third would end on line 19, past LAST
      *> DETAIL, 15, so it begins a page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9611R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9611r.txt".
           SELECT CHK ASSIGN TO "pb9611r.txt".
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
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 1.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
                   04  COLUMN 3 PIC Z9 SOURCE LINE-COUNTER.
               03  LINE PLUS 3.
                   04  COLUMN 1 PIC X VALUE "B".
                   04  COLUMN 3 PIC Z9 SOURCE LINE-COUNTER.
       01  D-2 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D-1.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE-COUNTER " LC-E.
           GENERATE D-2.
           GENERATE D-1.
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
