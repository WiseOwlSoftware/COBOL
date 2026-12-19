      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-9
      *> rules: [2002-SR-13.16.61.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR9 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VAL88.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE PIC 9 VALUE 5.
           88  CODE-LOW VALUES ARE 1 THRU 3.
           88  CODE-MID VALUE IS 4 5 6.
       01  WS-CODE-E PIC X.
       PROCEDURE DIVISION.
           IF CODE-LOW
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           IF CODE-MID
               DISPLAY "MID"
           ELSE
               DISPLAY "NOT MID"
           END-IF
           SET CODE-LOW TO TRUE
           MOVE WS-CODE TO WS-CODE-E
           DISPLAY WS-CODE-E
           IF CODE-LOW
               DISPLAY "LOW"
           ELSE
               DISPLAY "NOT LOW"
           END-IF
           STOP RUN.
