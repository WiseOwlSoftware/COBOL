      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-24
      *> rules: [2002-GR-14.8.47.3-24, 2014-SR-14.9.47.2-19,
      *>    2014-GR-14.9.47.3-25]
      *> accept: [2002, 2014]
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR24 (§2014:14.9.47.3 GR25 likewise): with no
      *> end-of-page condition the NOT END-OF-PAGE phrase is executed.
      *> "If a procedure branching or conditional statement that causes
      *> explicit transfer of control is executed, control is
      *> transferred in accordance with the rules for that statement";
      *> otherwise control goes to the end of the WRITE statement.
      *> The two lines are lines 2 and 3 of a page whose footing starts
      *> at 8. The first WRITE takes the phrase and goes on after it.
      *> In the second one the phrase is a GO TO: P2 follows, and
      *> NO TRANSFER is not displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRNEOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PRTOUT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT
           LINAGE IS 10 LINES WITH FOOTING AT 8.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X(5) VALUE "NONE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT
           WRITE PRT-REC FROM "LINE ONE" AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE "EOP" TO WS-FLAG
                   DISPLAY "EOP BRANCH"
               NOT AT END-OF-PAGE
                   MOVE "NEOP" TO WS-FLAG
                   DISPLAY "NOT EOP BRANCH"
           END-WRITE
           DISPLAY "AFTER WRITE " WS-FLAG
           WRITE PRT-REC FROM "LINE TWO" AFTER ADVANCING 1 LINE
               NOT AT END-OF-PAGE
                   GO TO P2
           END-WRITE
           DISPLAY "NO TRANSFER"
           CLOSE PRT
           STOP RUN.
       P2.
           DISPLAY "TRANSFERRED"
           CLOSE PRT
           STOP RUN.
