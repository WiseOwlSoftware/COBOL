      *>--- conformance-case
      *> id: 2002-RV-15_5-T22_13-2
      *> rules: [2002-RV-15.5-T22.13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.5 Table 22 row 13 (Intrinsic functions). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.18.3 RV1 via 15.81.3: window end year is argument-2
      *> + argument-3; the century of the result shows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYMDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC 9(8).
       01 WS-E PIC Z(7)9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (991231, 50, 2002)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (101231, 50, 2002)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (520101, 50, 2002)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (530101, 50, 2002)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           COMPUTE WS-R = FUNCTION DATE-TO-YYYYMMDD (981002, -10, 1994)
           MOVE WS-R TO WS-E
           DISPLAY WS-E
           STOP RUN.
