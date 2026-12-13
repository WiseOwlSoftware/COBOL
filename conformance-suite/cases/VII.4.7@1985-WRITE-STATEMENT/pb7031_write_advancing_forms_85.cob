      *>--- conformance-case
      *> id: pb7031_write_advancing_forms_85
      *> rules: [1985-SR-VII.4.7.3-3, 1985-SR-VII.4.7.3-5,
      *>     1985-SR-VII.4.7.3-6, 1985-SR-VII.4.7.3-7,
      *>     1985-SR-VII.4.7.3-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.3 SR3, SR5 to SR8 (THE WRITE STATEMENT), the legal
      *> forms. P has LINAGE IS 6 LINES WITH FOOTING AT 5 (SR8: the
      *> END-OF-PAGE and NOT END-OF-PAGE phrases need a LINAGE clause).
      *> LINAGE-COUNTER is 1 after OPEN and a write adds the advance
      *> (§1985:VII.3.7.4 GR9c.2):
      *>   Z: ADVANCING 0 LINES, integer-1 may be zero (SR5): counter
      *>      stays 1. No end-of-page phrase.
      *>   A: AFTER ADVANCING 2 LINES AT END-OF-PAGE: counter 3, less
      *>      than footing 5, so no end-of-page condition.
      *>   B: AFTER ADVANCING 2 LINES AT END-OF-PAGE: counter 5, the
      *>      footing line: end-of-page imperative runs
      *>      (§1985:VII.4.7.4 GR18).
      *>   C: AFTER ADVANCING PAGE with no END-OF-PAGE phrase (SR7
      *>      forbids both in one statement): counter 1 (GR9c.1).
      *>   D: BEFORE ADVANCING 1 LINE NOT AT END-OF-PAGE: counter 2,
      *>      NOT END-OF-PAGE is executed (§1985:VII.4.7.4 GR9).
      *> The file Q has no LINAGE clause, so SR3 (no ADVANCING
      *> mnemonic-name with LINAGE) allows the mnemonic-name
      *> TOP-FORM that SPECIAL-NAMES (SR6) ties to the implementor-name
      *> C01; its write completes with status 00. The position the
      *> mnemonic names is the implementor's and is not read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-FORM.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb7031h-p.prt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT Q ASSIGN TO "pb7031h-q.prt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS Q-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 6 LINES WITH FOOTING AT 5.
       01  P-REC PIC X(4).
       FD  Q.
       01  Q-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  Q-ST PIC XX.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P Q.
           MOVE "ZERO" TO P-REC.
           WRITE P-REC AFTER ADVANCING 0 LINES.
           MOVE LINAGE-COUNTER OF P TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "Z LC " WS-LC-E.
           MOVE "AAAA" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "A EOP"
               NOT AT END-OF-PAGE DISPLAY "A NOT EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF P TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "A LC " WS-LC-E.
           MOVE "BBBB" TO P-REC.
           WRITE P-REC AFTER ADVANCING 2 LINES
               AT END-OF-PAGE DISPLAY "B EOP"
               NOT AT END-OF-PAGE DISPLAY "B NOT EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF P TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "B LC " WS-LC-E.
           MOVE "CCCC" TO P-REC.
           WRITE P-REC AFTER ADVANCING PAGE.
           MOVE LINAGE-COUNTER OF P TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "C LC " WS-LC-E.
           MOVE "DDDD" TO P-REC.
           WRITE P-REC BEFORE ADVANCING 1 LINE
               NOT AT END-OF-PAGE DISPLAY "D NOT EOP"
           END-WRITE.
           MOVE LINAGE-COUNTER OF P TO WS-LC.
           MOVE WS-LC TO WS-LC-E.
           DISPLAY "D LC " WS-LC-E.
           MOVE "QQQQ" TO Q-REC.
           WRITE Q-REC AFTER ADVANCING TOP-FORM.
           DISPLAY "Q STATUS " Q-ST.
           CLOSE P Q.
           STOP RUN.
