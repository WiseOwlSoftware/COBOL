      *>--- conformance-case
      *> id: SR-14_9_18_3-5
      *> rules: [SR-14.9.18.3-5, FMT-14.9.18.2]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.3 SR5 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.18.4 GR1b) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'BEFORE CALL'
           CALL 'SUBPROG'
           DISPLAY 'BACK IN MAIN'
           GOBACK.
       END PROGRAM MAINPROG.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 999 VALUE 999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY 'IN DECLARATIVE'
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       SUB-PARA.
           ADD 1 TO WS-NUM
           DISPLAY 'NOT REACHED'
           GOBACK.
       END PROGRAM SUBPROG.
