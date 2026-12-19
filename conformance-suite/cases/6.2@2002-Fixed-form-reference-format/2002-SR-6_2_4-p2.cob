      *>--- conformance-case
      *> id: 2002-SR-6_2_4-p2
      *> rules: [2002-SR-6.2.4-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.4 p2 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(
      -    4).
       01 WS-TOTAL-AMOUNT PIC 9(6).
       01  WS-NUM-E PIC ZZZ9.
       01  WS-TOTAL-AMOUNT-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
           MOVE 12
      -        34 TO WS-NUM
           COMPUTE WS-TOTAL-AM
      -    OUNT = WS-NUM * 2
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           MOVE WS-TOTAL-AMOUNT TO WS-TOTAL-AMOUNT-E
           DISPLAY WS-TOTAL-AMOUNT-E
           STOP RUN.
