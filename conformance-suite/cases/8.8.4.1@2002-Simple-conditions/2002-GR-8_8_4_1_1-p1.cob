      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p1
      *> rules: [2002-GR-8.8.4.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 p1 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELCOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 5.
       01 B PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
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
           IF A = 5
               DISPLAY "EQ TRUE"
           ELSE
               DISPLAY "EQ FALSE"
           END-IF
           IF A NOT EQUAL TO B
               DISPLAY "NE TRUE"
           ELSE
               DISPLAY "NE FALSE"
           END-IF
           IF B <= A
               DISPLAY "LE TRUE"
           ELSE
               DISPLAY "LE FALSE"
           END-IF
           IF B >= 7
               DISPLAY "GE TRUE"
           ELSE
               DISPLAY "GE FALSE"
           END-IF
           STOP RUN.
