      *>--- conformance-case
      *> id: GR-14_9_49_4-2
      *> rules: [GR-14.9.49.4-2]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.49.4 GR2 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.49.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOWUSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A      PIC 9(3) VALUE 10.
       01  WS-Z      PIC 9(3) VALUE 0.
       01  WS-Q      PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FLOW-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-FLOW-USE.
       FLOW-PARA.
           DISPLAY "IN FLOW"
           RESUME AT NEXT STATEMENT.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN SIZE"
           DIVIDE WS-A BY WS-Z GIVING WS-Q
           DISPLAY "BACK IN SIZE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           DISPLAY "MAIN START"
           DIVIDE WS-A BY WS-Z GIVING WS-Q
           DISPLAY "MAIN END"
           STOP RUN.
