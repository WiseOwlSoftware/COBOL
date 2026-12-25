      *>--- conformance-case
      *> id: linage-footing-of-zero-and-page-size-of-zero-at-write
      *> rules: [2002-GR-13.16.32.3-6, 2014-GR-13.18.34.3-6,
      *>    GR-13.18.34.4-6, 2002-GR-13.16.32.3-3, 2014-GR-13.18.34.3-3,
      *>    GR-13.18.34.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.3-46, A.4.11, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR6 (§2014:13.18.34.3 GR6, §2023:13.18.34.4
      *> GR6): "The page size shall be greater than zero" and "The
      *> footing start shall be greater than zero and not greater than
      *> the page size", else "the EC-I-O-LINAGE exception condition is
      *> set to exist". Execution continues here with the statement that
      *> follows (RESUME AT NEXT STATEMENT); from there on
      *> LINAGE-COUNTER is 0, and all later WRITE statements for the
      *> file set the condition again. The declaratives do not show the
      *> counter: the text does not say when the 0 is stored.
      *> P1 has a footing start of 0 when it is opened: the OPEN and the
      *> WRITE set the condition.
      *> P2 has a page size of 3 when it is opened: the OPEN and the
      *> WRITE of A do not set it. The size becomes 0, which the WRITE
      *> of B with ADVANCING PAGE reads: it sets the condition, and so
      *> does the WRITE of C. The size is 3 again before the WRITE of D
      *> with ADVANCING PAGE, which sets the condition all the same, and
      *> the counter remains 0: "all subsequent WRITE statements
      *> referencing the file cause the EC-I-O-LINAGE exception
      *> condition to continue to exist until the file is closed". A
      *> compiler that takes the values anew at D displays no
      *> condition and a counter of 1.
      *> A compiler that checks the page size only, or only at the OPEN,
      *> displays fewer lines.
       >>TURN EC-I-O-LINAGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNZERO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "lnzero1.prt" FILE STATUS IS W-F1.
           SELECT P2 ASSIGN TO "lnzero2.prt" FILE STATUS IS W-F2.
       DATA DIVISION.
       FILE SECTION.
       FD  P1 LINAGE IS 3 LINES WITH FOOTING AT W-FOOT.
       01  R1 PIC X.
       FD  P2 LINAGE IS W-SIZE LINES.
       01  R2 PIC X.
       WORKING-STORAGE SECTION.
       01  W-FOOT PIC 9 VALUE 0.
       01  W-SIZE PIC 9 VALUE 3.
       01  W-F1   PIC XX.
       01  W-F2   PIC XX.
       01  W-LC   PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE FILE P1.
       D1-P.
           DISPLAY "  EC-I-O-LINAGE P1".
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LINAGE FILE P2.
       D2-P.
           DISPLAY "  EC-I-O-LINAGE P2".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "OPEN P1".
           OPEN OUTPUT P1.
           PERFORM SHOW-1.
           DISPLAY "WRITE P1".
           MOVE "A" TO R1.
           WRITE R1.
           PERFORM SHOW-1.
           DISPLAY "OPEN P2".
           OPEN OUTPUT P2.
           DISPLAY "WRITE P2 A".
           MOVE "A" TO R2.
           WRITE R2 AFTER ADVANCING 1 LINE.
           MOVE 0 TO W-SIZE.
           DISPLAY "WRITE P2 B".
           MOVE "B" TO R2.
           WRITE R2 AFTER ADVANCING PAGE.
           PERFORM SHOW-2.
           DISPLAY "WRITE P2 C".
           MOVE "C" TO R2.
           WRITE R2 AFTER ADVANCING 1 LINE.
           PERFORM SHOW-2.
           MOVE 3 TO W-SIZE.
           DISPLAY "WRITE P2 D".
           MOVE "D" TO R2.
           WRITE R2 AFTER ADVANCING PAGE.
           PERFORM SHOW-2.
           STOP RUN.
       SHOW-1.
           MOVE LINAGE-COUNTER OF P1 TO W-LC.
           DISPLAY "  LINAGE-COUNTER P1" W-LC.
       SHOW-2.
           MOVE LINAGE-COUNTER OF P2 TO W-LC.
           DISPLAY "  LINAGE-COUNTER P2" W-LC.
