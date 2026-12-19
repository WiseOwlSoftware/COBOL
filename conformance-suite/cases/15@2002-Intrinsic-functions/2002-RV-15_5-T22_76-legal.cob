      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_76-legal
      *> rules: [2002-RV-15.5-T22.76]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 76 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: YEAR-TO-YYYY converts argument-1 from YY to YYYY;
      *> argument-2 added to argument-3 ends a 100-year window
      *> (1946-2045 for 50, 1995). DISPLAY of unedited WS-YY breaks
      *> portability; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTOYYYY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OUT PIC Z(3)9.
       PROCEDURE DIVISION.
           COMPUTE WS-OUT = FUNCTION YEAR-TO-YYYY (4, 50, 1995)
           DISPLAY WS-OUT
           COMPUTE WS-OUT = FUNCTION YEAR-TO-YYYY (60, 50, 1995)
           DISPLAY WS-OUT
           COMPUTE WS-OUT = FUNCTION YEAR-TO-YYYY (45, 50, 1995)
           DISPLAY WS-OUT
           COMPUTE WS-OUT = FUNCTION YEAR-TO-YYYY (46, 50, 1995)
           DISPLAY WS-OUT
           STOP RUN.
