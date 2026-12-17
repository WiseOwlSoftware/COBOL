      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_1_1_1
      *> rules: [2002-FMT-8.8.4.1.1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1.1 (Relation conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 5.
       01 B PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
           IF A IS LESS THAN OR EQUAL TO B
               DISPLAY "LE TRUE"
           END-IF
           IF A + 2 IS >= B
               DISPLAY "GE TRUE"
           END-IF
           IF A IS NOT = 5
               DISPLAY "NE TRUE"
           ELSE
               DISPLAY "NE FALSE"
           END-IF
           IF 3 IS < A
               DISPLAY "LT TRUE"
           END-IF
           STOP RUN.
