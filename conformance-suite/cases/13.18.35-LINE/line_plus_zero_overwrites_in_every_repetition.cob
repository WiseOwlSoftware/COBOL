      *>--- conformance-case
      *> id: line_plus_zero_overwrites_in_every_repetition
      *> rules: [2002-GR-13.16.33.3-3, 2014-GR-13.18.35.3-3,
      *>    GR-13.18.35.4-3]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR3 (§2014:13.18.35.3 GR3, §2002:13.16.33.3
      *> GR3): no lines overlap "except that the non-space characters
      *> of a relative line specified with an integer-2 of zero will
      *> overwrite the corresponding characters of the preceding line".
      *> The entry with LINE PLUS 0 is repeated with STEP 2, and each
      *> repetition "behaves as though it had the same subordinate
      *> entries with the same relative LINE clauses" (§2023:13.18.38.4
      *> GR10 d), so the exception holds in the second repetition as in
      *> the first: the lines 4 and 6 have both texts and no exception
      *> condition is set to exist, though it is checked.
       >>TURN EC-REPORT-LINE-OVERLAP CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROREP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "zerorep.txt".
           SELECT CHK ASSIGN TO "zerorep.txt".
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

       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 2.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X(3) VALUE "ONE".
               03  LINE PLUS 0.
                   04  COLUMN 5 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       OV SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-LINE-OVERLAP.
       OV-P.
           DISPLAY "OVERLAP"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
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
