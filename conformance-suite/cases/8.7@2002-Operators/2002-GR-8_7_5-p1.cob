      *>--- conformance-case
      *> id: 2002-GR-8_7_5-p1
      *> rules: [2002-GR-8.7.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.7.5 p1 (Operators). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELOPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(2) VALUE 5.
       01 B PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A < B
               DISPLAY "LT TRUE"
           ELSE
               DISPLAY "LT FALSE"
           END-IF
           IF A > B
               DISPLAY "GT TRUE"
           ELSE
               DISPLAY "GT FALSE"
           END-IF
           IF A = B
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           IF A NOT = B
               DISPLAY "NE TRUE"
           ELSE
               DISPLAY "NE FALSE"
           END-IF
           IF A >= 5
               DISPLAY "GE TRUE"
           ELSE
               DISPLAY "GE FALSE"
           END-IF
           IF A <= 4
               DISPLAY "LE TRUE"
           ELSE
               DISPLAY "LE FALSE"
           END-IF
           IF B IS GREATER THAN OR EQUAL TO 7
               DISPLAY "GE2 TRUE"
           ELSE
               DISPLAY "GE2 FALSE"
           END-IF
           IF A IS LESS THAN B
               DISPLAY "LT2 TRUE"
           ELSE
               DISPLAY "LT2 FALSE"
           END-IF
           IF B IS NOT GREATER THAN A
               DISPLAY "NGT TRUE"
           ELSE
               DISPLAY "NGT FALSE"
           END-IF
           STOP RUN.
