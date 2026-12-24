      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-18
      *> rules: [1985-GR-XV.3.2.4-18]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines come from a debugging section,
      *>   which runs only while the object time switch is on, and "This switch
      *>   cannot be addressed in the program; it is controlled outside the
      *>   COBOL environment" (§1985:XV.1.3.4 p1).
      *> §1985:XV.3.2.4 GR18 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGOTO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PASSES PIC 9 VALUE 0.
       01  LINE-1 PIC X(6) VALUE SPACES.
       01  LINE-2 PIC X(6) VALUE SPACES.
       01  LINE-3 PIC X(6) VALUE SPACES.
       01  CNT    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON PARA-B.
       DBG-PARA.
           ADD 1 TO CNT.
           IF CNT = 1 MOVE DEBUG-LINE TO LINE-1.
           IF CNT = 2 MOVE DEBUG-LINE TO LINE-2.
           IF CNT = 3 MOVE DEBUG-LINE TO LINE-3.
           DISPLAY "[" DEBUG-NAME "] [" DEBUG-CONTENTS (1:12) "]".
       END DECLARATIVES.
       MAIN SECTION.
       PARA-A.
           ADD 1 TO PASSES.
           IF PASSES < 3
               GO TO PARA-B.
           GO TO PARA-B.
       PARA-X.
           DISPLAY "SKIPPED".
       PARA-B.
           IF PASSES < 3
               GO TO PARA-A.
           IF LINE-1 = SPACES
               DISPLAY "DEBUG-LINE IS SPACES".
           IF LINE-1 = LINE-2
               DISPLAY "SAME STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "SAME STATEMENT, ANOTHER DEBUG-LINE".
           IF LINE-1 = LINE-3
               DISPLAY "ANOTHER STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "ANOTHER STATEMENT, ANOTHER DEBUG-LINE".
           STOP RUN.
