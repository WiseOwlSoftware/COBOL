      *>--- conformance-case
      *> id: pb9610_overlap_is_of_lines_not_of_the_space_between
      *> rules: [2002-GR-13.16.33.3-3, 2014-GR-13.18.35.3-3,
      *>    GR-13.18.35.4-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: no rule says how far a group of lines extends,
      *> and
      *>   none says whether the lines of two presentations of a group
      *>   are compared. This is what we decided (docs/conformance,
      *>   kb/Work PB9610).
      *> §2023:13.18.35.4 GR1: a LINE clause defines "a report line, or
      *> set of report lines"; GR7: "Any unoccupied lines on the page
      *> result in a blank line." So a group is the lines it prints,
      *> not the space between them, and two groups overlap when they
      *> have a line in common. D-IN: lines 3 and 7, then 5 and 6, each
      *> pair under its own PRESENT WHEN clause. Lines 5 and 6 are
      *> unoccupied by the first pair, so no condition exists, the page
      *> has the four lines in order, and LINE-COUNTER is 6, the last
      *> line printed. D-DOWN: LINE 10, then LINE 9, so LINE-COUNTER is
      *> 9. The second GENERATE finds 10 greater than 9 (GR4 b), so the
      *> group is printed on the same page, and its line 10 is on the
      *> line 10 that is there: EC-REPORT-LINE-OVERLAP.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9610I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb9610i.txt".
           SELECT CHK ASSIGN TO "pb9610i.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-A PIC 9 VALUE 1.
       01  WS-B PIC 9 VALUE 1.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  D-IN TYPE DE.
           02  PRESENT WHEN WS-A = 1.
               03  LINE 3.
                   04  COLUMN 1 PIC X(2) VALUE "A3".
               03  LINE 7.
                   04  COLUMN 1 PIC X(2) VALUE "A7".
           02  PRESENT WHEN WS-B = 1.
               03  LINE 5.
                   04  COLUMN 1 PIC X(2) VALUE "B5".
               03  LINE 6.
                   04  COLUMN 1 PIC X(2) VALUE "B6".
       01  D-DOWN TYPE DE.
           02  LINE 10 PRESENT WHEN WS-A = 1.
               03  COLUMN 1 PIC X(3) VALUE "D10".
           02  LINE 9 PRESENT WHEN WS-B = 1.
               03  COLUMN 1 PIC X(2) VALUE "D9".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           MOVE LINE-COUNTER TO LC-E
           DISPLAY "OVERLAP AFTER LINE " LC-E
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D-IN.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "INTERLEAVED " LC-E.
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
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE D-DOWN.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "DOWN " LC-E.
           GENERATE D-DOWN.
           DISPLAY "NOT REACHED".
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-CR
                   MOVE 0 TO WS-I
               ELSE
                   ADD 1 TO WS-I
                   IF CHK-REC NOT = SPACE
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:7) "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
