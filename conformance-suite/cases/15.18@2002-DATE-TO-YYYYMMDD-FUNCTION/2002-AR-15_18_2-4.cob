      *>--- conformance-case
      *> id: 2002-AR-15_18_2-4
      *> rules: [2002-AR-15.18.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.18.2 AR4 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2YMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES1 PIC 9(8).
       01 RES2 PIC 9(8).
       01  RES1-E PIC ZZZZZZZ9.
       01  RES2-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE RES1 = FUNCTION DATE-TO-YYYYMMDD(851003, 50, 2002)
           COMPUTE RES2 = FUNCTION DATE-TO-YYYYMMDD(851003, 200, 1601)
           MOVE RES1 TO RES1-E
           DISPLAY RES1-E
           MOVE RES2 TO RES2-E
           DISPLAY RES2-E
           STOP RUN.
