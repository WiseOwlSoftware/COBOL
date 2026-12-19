      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_1
      *> rules: [2002-RV-15.33-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.33 Table 1 row 1 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 15.33 is HIGHEST-ALGEBRAIC: an Alphanumeric
      *> argument gives a Numeric function. The test uses only
      *> UPPER-CASE/NUMVAL and DISPLAYs unedited numeric WS-N; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNTYPE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-E        PIC ZZ9.
       01  WS-R        PIC 9(4) VALUE ZERO.
       01  WS-D        PIC Z(4)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO WS-E
           COMPUTE WS-R = FUNCTION HIGHEST-ALGEBRAIC(WS-E) + 1
           MOVE WS-R TO WS-D
           DISPLAY WS-D
           STOP RUN.
