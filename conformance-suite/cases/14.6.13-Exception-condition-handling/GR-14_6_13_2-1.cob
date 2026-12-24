      *>--- conformance-case
      *> id: GR-14_6_13_2-1
      *> rules: [GR-14.6.13.2-1, 2014-GR-14.6.12.2-1]
      *> accept: {from: 2014}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 GR1 (Exception condition handling). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.6.13.2
      *> GR1) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLEXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 B PIC 1(4) USAGE DISPLAY.
       01 X REDEFINES G PIC X(4).
       01 B2 PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-EXC SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D-PARA.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           MOVE "1201" TO X
           IF B IS BOOLEAN
               DISPLAY "NOT RAISED IN CLASS TEST"
           ELSE
               DISPLAY "NOT RAISED IN CLASS TEST"
           END-IF
           MOVE B TO B2
           DISPLAY "DONE"
           STOP RUN.
