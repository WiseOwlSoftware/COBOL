      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-7
      *> rules: [2002-SR-13.16.61.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.2 SR7 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 5.
          88 ODD-A VALUES ARE 1 3 5 7 9.
          88 ODD-B VALUE IS 1 3 5 7 9.
          88 FOUR-A VALUES 4.
          88 FOUR-B VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF ODD-A
              DISPLAY "ODD-A"
           END-IF
           IF ODD-B
              DISPLAY "ODD-B"
           END-IF
           MOVE 4 TO WS-N
           IF FOUR-A
              DISPLAY "FOUR-A"
           END-IF
           IF FOUR-B
              DISPLAY "FOUR-B"
           END-IF
           IF NOT ODD-A AND NOT ODD-B
              DISPLAY "EVEN"
           END-IF
           STOP RUN.
