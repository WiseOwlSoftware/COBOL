      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_2
      *> rules: [2002-RV-15.46-T1.2, 2014-RV-15.6-T22.48,
      *>    2014-RV-15.54-T1.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.46 Table 1 row 2 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.46 is LOWEST-ALGEBRAIC (count 15.6 ABS ... 15.45
      *> LOWER-CASE, 15.46 LOWEST-ALGEBRAIC): 'Integer | Integer'; the
      *> test uses MAX and DISPLAYs an unedited numeric; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-I      PIC S9(2) VALUE 5.
       01  WS-E      PIC -(5)9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOWEST-ALGEBRAIC(WS-I) TO WS-E
           DISPLAY WS-E
           MOVE FUNCTION MOD(FUNCTION LOWEST-ALGEBRAIC(WS-I) 7)
               TO WS-E
           DISPLAY WS-E
           STOP RUN.
