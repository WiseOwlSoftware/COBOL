      *>--- conformance-case
      *> id: page_fit_counts_a_step_past_an_absent_line
      *> rules: [2002-GR-13.16.33.3-4, 2014-GR-13.18.35.3-4,
      *>    GR-13.18.35.4-4]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR4 c (§2014:13.18.35.3 GR4 c,
      *> §2002:13.16.33.3 GR4 c): the page fit test computes "the
      *> expected position of the last line of the report group", and a
      *> PRESENT WHEN clause is "taken into account"; an OCCURS clause
      *> adds "the vertical interval between successive occurrences"
      *> once for each occurrence beyond the first. D-1 has the line A
      *> and the line B, three lines below it, twice with STEP 5; B is
      *> absent. The interval between the two A is 5, not less because
      *> B is absent. D-0 prints the lines 4 to 10. The lines of D-1
      *> would be 11 and 16, and LAST DETAIL is 15, so D-1 begins a
      *> page: 4 and 9. After one more D-0 on line 10 the second D-1
      *> begins a page for the same reason.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FITSTEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "fitstep.txt".
           SELECT CHK ASSIGN TO "fitstep.txt".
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
       01  WS-B PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D-0 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "-".
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 5.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE PLUS 3 PRESENT WHEN WS-B = 1.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           PERFORM 7 TIMES
               GENERATE D-0
           END-PERFORM.
           GENERATE D-1.
           GENERATE D-0.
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
