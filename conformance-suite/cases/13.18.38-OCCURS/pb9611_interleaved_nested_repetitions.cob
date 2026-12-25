      *>--- conformance-case
      *> id: pb9611_interleaved_nested_repetitions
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

      *> §2023:13.18.38.3 SR26: integer-3 "shall be sufficient to
      *> prevent the overlapping of any line". §2023:13.18.38.4 GR12 c
      *> and d place the lines. D-1: the inner repetition has a line
      *> every second line, three times; the outer one repeats it one
      *> line lower. The first body group begins on FIRST DETAIL, 4, so
      *> the lines of the first outer repetition are 4, 6 and 8, and
      *> those of the second 5, 7 and 9. Each line shows the two
      *> repetitions it belongs to. D-2: an absolute line and a
      *> relative one, twice with STEP 1. The lines 11 and 14 and the
      *> lines 12 and 15 interleave; the absolute lines, 11 and 12, are
      *> in increasing order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9611N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9611n.txt".
           SELECT CHK ASSIGN TO "pb9611n.txt".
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
           02  OCCURS 2 TIMES STEP 1 VARYING R-O.
               03  LINE PLUS 2 OCCURS 3 TIMES STEP 2 VARYING R-I.
                   04  COLUMN 1 PIC 9 SOURCE R-O.
                   04  COLUMN 3 PIC 9 SOURCE R-I.
       01  D-2 TYPE DE.
           02  OCCURS 2 TIMES STEP 1.
               03  LINE 11.
                   04  COLUMN 1 PIC X(3) VALUE "ABS".
               03  LINE PLUS 3.
                   04  COLUMN 1 PIC X(3) VALUE "REL".
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D-1.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE-COUNTER " LC-E.
           GENERATE D-2.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE-COUNTER " LC-E.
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
