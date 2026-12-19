      *>--- conformance-case
      *> id: 2002-GR-15_4-p4
      *> rules: [2002-GR-15.4-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.4 p4 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JULTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-JUL  PIC 9(7).
       01 WS-YEAR PIC 9(4).
       01 WS-DDD  PIC 9(3).
       01  WS-JUL-E PIC ZZZZZZ9.
       01  WS-YEAR-E PIC ZZZ9.
       01  WS-DDD-E PIC ZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER
               (FUNCTION INTEGER-OF-DATE (20000301))
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           DIVIDE WS-JUL BY 1000 GIVING WS-YEAR REMAINDER WS-DDD
           MOVE WS-YEAR TO WS-YEAR-E
           DISPLAY WS-YEAR-E
           MOVE WS-DDD TO WS-DDD-E
           DISPLAY WS-DDD-E
           COMPUTE WS-JUL = FUNCTION DAY-OF-INTEGER
               (FUNCTION INTEGER-OF-DATE (19991231))
           MOVE WS-JUL TO WS-JUL-E
           DISPLAY WS-JUL-E
           IF FUNCTION INTEGER-OF-DAY (2000061) =
              FUNCTION INTEGER-OF-DATE (20000301)
               DISPLAY "SAME DAY"
           ELSE
               DISPLAY "DIFFERENT DAY"
           END-IF
           STOP RUN.
