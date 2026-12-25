      *>--- conformance-case
      *> id: SR-14_9_19_3-1
      *> rules: [SR-14.9.19.3-1, 2014-SR-14.9.18.2-1, SR-14.9.19.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.19.3 SR1 (IF statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IFTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF A = 1
               DISPLAY "A1"
               MOVE 1 TO B
               IF B = 1
                   DISPLAY "B1"
               ELSE
                   DISPLAY "B-NOT-1".
           MOVE 2 TO A.
           IF A = 1
               DISPLAY "A1-AGAIN"
               IF B = 1
                   DISPLAY "B1-AGAIN"
               ELSE
                   DISPLAY "SHOULD-NOT"
           ELSE
               DISPLAY "ELSE-OF-OUTER"
               DISPLAY "SECOND-IMPERATIVE".
           DISPLAY "DONE".
           STOP RUN.
