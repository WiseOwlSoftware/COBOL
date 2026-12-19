      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-25
      *> rules: [2002-SR-13.16.61.2-25]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR25 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VAL88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 9 VALUE 3.
           88  LOW-CODE VALUES ARE 1 THRU 4
                   WHEN SET TO FALSE IS 9.
       01  WS-CODE-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF LOW-CODE
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           SET LOW-CODE TO FALSE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           IF LOW-CODE
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           SET LOW-CODE TO TRUE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           STOP RUN.
