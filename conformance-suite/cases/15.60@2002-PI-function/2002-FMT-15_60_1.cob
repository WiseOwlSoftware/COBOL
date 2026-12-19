      *>--- conformance-case
      *> id: 2002-FMT-15_60_1
      *> rules: [2002-FMT-15.60.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.60.1 (PI function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: never DISPLAY an unedited numeric item. DISPLAY WS-P (PIC
      *> 9) shows a numeric item whose device form the implementor
      *> chooses; PI is 3 + .14159265; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PITEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E PIC 9.9(6).
       PROCEDURE DIVISION.
           COMPUTE WS-E = FUNCTION PI
           DISPLAY WS-E
           IF FUNCTION PI > 3.14159 AND FUNCTION PI < 3.1416
              DISPLAY "PI NO ARGS OK"
           ELSE
              DISPLAY "PI BAD"
           END-IF
           STOP RUN.
