      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-5
      *> rules: [1985-GR-XV.3.2.4-5, 1985-GR-XV.1.1-p1]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines come from a debugging section,
      *>   which runs only while the object time switch is on, and "This switch
      *>   cannot be addressed in the program; it is controlled outside the
      *>   COBOL environment" (§1985:XV.1.3.4 p1).
      *> §1985:XV.3.2.4 GR5 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC 9 VALUE 0.
       01  W-B PIC 9 VALUE 0.
       01  W-A-E PIC X.
       01  W-B-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF W-A.
       DBG-1.
           MOVE W-A TO W-A-E
           DISPLAY "DEBUG " W-A-E.
       DBG-P SECTION.
           USE FOR DEBUGGING ON P3.
       DBG-2.
           DISPLAY "DEBUG P3".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           MOVE 5 TO W-A.
           DISPLAY "AFTER SET".
           MOVE W-A TO W-B.
           MOVE W-B TO W-B-E
           DISPLAY "AFTER USE " W-B-E.
           MOVE 2 TO W-A.
           DISPLAY "BEFORE GO TO".
           GO TO P2 P3 DEPENDING ON W-A.
       P2.
           DISPLAY "IN P2".
           STOP RUN.
       P3.
           DISPLAY "IN P3".
           STOP RUN.
