      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-7
      *> rules: [1985-GR-XV.3.2.4-7]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines come from a debugging section,
      *>   which runs only while the object time switch is on, and "This switch
      *>   cannot be addressed in the program; it is controlled outside the
      *>   COBOL environment" (§1985:XV.1.3.4 p1).
      *> §1985:XV.3.2.4 GR7 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 W-A PIC 99 VALUE 1.
       01  W-A-E PIC Z9.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P1.
       DBG-PARA.
           DISPLAY "DEBUG P1".
       DBG-A SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF W-A.
       DBG-A-PARA.
           MOVE W-A TO W-A-E
           DISPLAY "DEBUG W-A " W-A-E.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           ADD W-A W-A TO W-A.
           DISPLAY "ADDED".
           IF CNT = 0 MOVE 4 TO W-A MOVE 5 TO W-A.
           DISPLAY "MOVED".
           PERFORM P1 3 TIMES.
           STOP RUN.
       P1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "P1 " CNT-E.
