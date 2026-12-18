      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-5
      *> rules: [2002-GR-14.8.18.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.3 GR5 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01 WS-B PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-A = 2
               DISPLAY "THEN-BRANCH"
               MOVE 5 TO WS-B
           ELSE
               DISPLAY "ELSE-FIRST"
               ADD 3 TO WS-B
               DISPLAY "ELSE-SECOND"
           END-IF
           DISPLAY WS-B
           DISPLAY "AFTER-IF"
           STOP RUN.
