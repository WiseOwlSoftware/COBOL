      *>--- conformance-case
      *> id: 1985-GR-XV_3_2_4-6
      *> rules: [1985-GR-XV.3.2.4-6]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its expected lines come from a debugging section,
      *>   which runs only while the object time switch is on, and "This switch
      *>   cannot be addressed in the program; it is controlled outside the
      *>   COBOL environment" (§1985:XV.1.3.4 p1).
      *> §1985:XV.3.2.4 GR6 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-X PIC 9 VALUE 0.
       01  W-X-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON W-X.
       D-PAR.
           MOVE W-X TO W-X-E
           DISPLAY "DEBUG " W-X-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PAR.
           MOVE 5 TO W-X.
           MOVE W-X TO W-X-E
           DISPLAY "VALUE " W-X-E.
           STOP RUN.
