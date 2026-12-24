      *>--- conformance-case
      *> id: 2002-GR-13_16_32_3-1
      *> rules: [2002-GR-13.16.32.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.3 GR1 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> output must DISPLAY no unedited numeric item, but WS-EOP and
      *> WS-OK are PIC 9(2). GR1: without FOOTING, no end-of-page
      *> independent of the page overflow condition exists; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINAGET.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 5 LINES
           LINES AT TOP 2
           LINES AT BOTTOM 2.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-EOP PIC 9(2) VALUE 0.
       01  WS-OK  PIC 9(2) VALUE 0.
       01  WS-I   PIC 9(2) VALUE 0.
       01  WS-OUT PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 4
               MOVE "LINE" TO PRT-REC
               WRITE PRT-REC AFTER ADVANCING 1 LINE
                   AT END-OF-PAGE
                       ADD 1 TO WS-EOP
                   NOT AT END-OF-PAGE
                       ADD 1 TO WS-OK
               END-WRITE
           END-PERFORM
           CLOSE PRT-FILE
           MOVE WS-EOP TO WS-OUT
           DISPLAY "EOP COUNT " WS-OUT
           MOVE WS-OK TO WS-OUT
           DISPLAY "OK COUNT " WS-OUT
           STOP RUN.
