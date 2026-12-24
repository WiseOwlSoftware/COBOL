      *>--- conformance-case
      *> id: GR-14_9_18_4-6
      *> rules: [GR-14.9.18.4-6, 2014-GR-14.9.17.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.4 GR6 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP"
           DISPLAY "BACK IN MAIN"
           STOP RUN.
       END PROGRAM MAINP.
       >>TURN EC-SIZE EC-FLOW-GLOBAL-GOBACK CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN DECLARATIVE"
           GOBACK.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           COMPUTE X = X + 1
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUBP.
