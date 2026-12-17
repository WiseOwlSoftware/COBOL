      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_57
      *> rules: [2002-SR-8.10-T1.57]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 57 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T57.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 YYYYDDD PIC 9(7).
       01 WS-JD   PIC 9(7).
       PROCEDURE DIVISION.
           ACCEPT WS-JD FROM DAY YYYYDDD
           MOVE WS-JD TO YYYYDDD
           IF YYYYDDD > 1600000
               DISPLAY "OK"
           ELSE
               DISPLAY "BAD"
           END-IF
           STOP RUN.
