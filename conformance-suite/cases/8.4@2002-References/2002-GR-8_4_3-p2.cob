      *>--- conformance-case
      *> id: 2002-GR-8_4_3-p2
      *> rules: [2002-GR-8.4.3-p2, 2014-GR-8.4.3-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.3 p2 (References). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9 VALUE 3.
          88 LOW-CODE VALUE 1 THRU 3.
          88 HIGH-CODE VALUE 7 8 9.
       01  WS-CODE-E PIC X.
       PROCEDURE DIVISION.
           IF LOW-CODE
              DISPLAY "LOW"
           ELSE
              DISPLAY "NOT LOW"
           END-IF
           SET HIGH-CODE TO TRUE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           IF HIGH-CODE
              DISPLAY "HIGH"
           ELSE
              DISPLAY "NOT HIGH"
           END-IF
           IF LOW-CODE
              DISPLAY "LOW"
           ELSE
              DISPLAY "NOT LOW"
           END-IF
      *> HIGH-CODE is the set 7 8 9: true for each value, not for 6.
           PERFORM VARYING WS-CODE FROM 6 BY 1 UNTIL WS-CODE > 8
              MOVE WS-CODE TO WS-CODE-E
              IF HIGH-CODE
                 DISPLAY WS-CODE-E " HIGH"
              ELSE
                 DISPLAY WS-CODE-E " NOT HIGH"
              END-IF
           END-PERFORM
           MOVE 9 TO WS-CODE
           IF HIGH-CODE
              DISPLAY "9 HIGH"
           ELSE
              DISPLAY "9 NOT HIGH"
           END-IF
           STOP RUN.
