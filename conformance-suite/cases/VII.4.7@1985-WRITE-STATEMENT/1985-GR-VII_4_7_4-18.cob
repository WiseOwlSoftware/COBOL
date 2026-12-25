      *>--- conformance-case
      *> id: 1985-GR-VII_4_7_4-18
      *> rules: [1985-GR-VII.4.7.4-18, 1985-GR-VII.4.7.4-9]
      *> accept: [85]
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.4 GR18 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-FILE ASSIGN TO "w85c6-f.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N-FILE ASSIGN TO "w85c6-n.prt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS N-STATUS.
           SELECT X-FILE ASSIGN TO "w85c6-x.prt"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  F-REC PIC X(4).
       FD  N-FILE LINAGE IS 5 LINES WITH FOOTING AT 4.
       01  N-REC PIC X(4).
       FD  X-FILE LINAGE IS 5 LINES.
       01  X-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  N-STATUS PIC XX VALUE "??".
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  WS-N PIC 9 VALUE ZERO.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       01  USE-COUNT-E PIC X.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       N-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON N-FILE.
       N-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE PROCEDURE STATUS " N-STATUS.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-MAIN.
           OPEN OUTPUT F-FILE.
           MOVE LINAGE-COUNTER OF F-FILE TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "F OPEN                    LC " WS-LC-E.
           PERFORM P-F-AFTER-1 7 TIMES.
           PERFORM P-F-BEFORE-2 2 TIMES.
           CLOSE F-FILE.
           MOVE ZERO TO WS-N.
           OPEN OUTPUT N-FILE.
           PERFORM P-N 6 TIMES.
           CLOSE N-FILE.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "N USE PROCEDURE RAN " USE-COUNT-E " TIMES".
           MOVE ZERO TO WS-N.
           OPEN OUTPUT X-FILE.
           PERFORM P-X 6 TIMES.
           CLOSE X-FILE.
           STOP RUN.
       P-F-AFTER-1.
           ADD 1 TO WS-N.
           MOVE "FFFF" TO F-REC.
           WRITE F-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-F-BEFORE-2.
           ADD 1 TO WS-N.
           MOVE "GGGG" TO F-REC.
           WRITE F-REC BEFORE ADVANCING 2 LINES
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF F-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "F WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
       P-N.
           ADD 1 TO WS-N.
           MOVE "NNNN" TO N-REC.
           WRITE N-REC AFTER ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER OF N-FILE TO WS-LC.
           MOVE WS-N TO WS-N-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "N WRITE " WS-N-E " STATUS " N-STATUS " LC " WS-LC-E.
       P-X.
           ADD 1 TO WS-N.
           MOVE "XXXX" TO X-REC.
           WRITE X-REC AFTER ADVANCING 1 LINE
               AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " END-OF-PAGE     LC "
                       WS-LC-E
               NOT AT END-OF-PAGE
                   MOVE LINAGE-COUNTER OF X-FILE TO WS-LC
                   MOVE WS-N TO WS-N-E
                   MOVE WS-LC TO WS-LC-E
                   DISPLAY "X WRITE " WS-N-E " NOT END-OF-PAGE LC "
                       WS-LC-E
           END-WRITE.
