      *>--- conformance-case
      *> id: 2002-SR-8_7_5_2-7
      *> rules: [2002-SR-8.7.5.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5.2 SR7 (Relational operators). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GEREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           IF A >= B
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           MOVE 6 TO A
           IF A >= B
               DISPLAY "GT TRUE"
           ELSE
               DISPLAY "GT FALSE"
           END-IF
           MOVE 4 TO A
           IF A >= B
               DISPLAY "LT TRUE"
           ELSE
               DISPLAY "LT FALSE"
           END-IF
           IF A IS GREATER THAN OR EQUAL TO B
               DISPLAY "LONG TRUE"
           ELSE
               DISPLAY "LONG FALSE"
           END-IF
           STOP RUN.
