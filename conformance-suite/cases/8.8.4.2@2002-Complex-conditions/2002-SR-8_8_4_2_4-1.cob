      *>--- conformance-case
      *> id: 2002-SR-8_8_4_2_4-1
      *> rules: [2002-SR-8.8.4.2.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.2.4 SR1 (Complex conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBRCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 99 VALUE 7.
       PROCEDURE DIVISION.
           IF A > 5 AND < 10
               DISPLAY "IN RANGE"
           ELSE
               DISPLAY "OUT OF RANGE"
           END-IF
           IF A > 8 OR < 6
               DISPLAY "OUTSIDE YES"
           ELSE
               DISPLAY "OUTSIDE NO"
           END-IF
           IF A = 3 OR 7
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NO MATCH"
           END-IF
           IF A = 3 OR 4
               DISPLAY "MATCH2"
           ELSE
               DISPLAY "NO MATCH2"
           END-IF
           STOP RUN.
