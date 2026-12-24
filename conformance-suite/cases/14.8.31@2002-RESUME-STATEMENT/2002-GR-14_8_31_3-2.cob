      *>--- conformance-case
      *> id: 2002-GR-14_8_31_3-2
      *> rules: [2002-GR-14.8.31.3-2, 2014-GR-14.9.31.3-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.31.3 GR2 (RESUME statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RESUMET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       01 Z PIC 9 VALUE 0.
       01 Q PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "DECLARATIVE"
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           IF X = 1
               DIVIDE X BY Z GIVING Q
               DISPLAY "AFTER DIVIDE"
           END-IF
           DISPLAY "AFTER IF"
           STOP RUN.
