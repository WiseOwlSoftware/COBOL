      *>--- conformance-case
      *> id: SR-8_7_5_2-1
      *> rules: [SR-8.7.5.2-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.7.5.2 SR1 (Relational operators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF A < B
               DISPLAY "LT TRUE"
           ELSE
               DISPLAY "LT FALSE"
           END-IF
           IF A IS GREATER THAN B
               DISPLAY "GT TRUE"
           ELSE
               DISPLAY "GT FALSE"
           END-IF
           IF A = 3
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           IF A IS NOT EQUAL TO B
               DISPLAY "NE TRUE"
           ELSE
               DISPLAY "NE FALSE"
           END-IF
           IF B >= 5
               DISPLAY "GE TRUE"
           ELSE
               DISPLAY "GE FALSE"
           END-IF
           IF A <= 2
               DISPLAY "LE TRUE"
           ELSE
               DISPLAY "LE FALSE"
           END-IF
           IF A <> B
               DISPLAY "NE2 TRUE"
           ELSE
               DISPLAY "NE2 FALSE"
           END-IF
           IF B IS LESS THAN OR EQUAL TO 5
               DISPLAY "LE2 TRUE"
           ELSE
               DISPLAY "LE2 FALSE"
           END-IF
           STOP RUN.
