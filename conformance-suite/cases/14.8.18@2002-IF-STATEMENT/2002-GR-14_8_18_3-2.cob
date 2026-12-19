      *>--- conformance-case
      *> id: 2002-GR-14_8_18_3-2
      *> rules: [2002-GR-14.8.18.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.18.3 GR2 (IF statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFELSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9 VALUE 1.
       01  WS-A-E PIC X.
       PROCEDURE DIVISION.
           IF WS-A = 2 THEN
               DISPLAY "THEN"
               ADD 5 TO WS-A
           ELSE
               DISPLAY "ELSE-1"
               ADD 1 TO WS-A
               DISPLAY "ELSE-2"
           END-IF
           MOVE WS-A TO WS-A-E
           DISPLAY WS-A-E
           DISPLAY "AFTER"
           STOP RUN.
