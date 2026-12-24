      *>--- conformance-case
      *> id: GR-14_9_18_4-1
      *> rules: [GR-14.9.18.4-1, GR-14.9.18.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.4 GR1 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.18.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E
           STOP RUN.
       END PROGRAM MAINPROG.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LX PIC 9.
       PROCEDURE DIVISION USING LX.
       DECLARATIVES.
       SIZE-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           DISPLAY "IN DECL"
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           MOVE 7 TO LX
           MOVE 9 TO WS-N
           ADD 5 TO WS-N
           DISPLAY "NOT REACHED"
           GOBACK.
       END PROGRAM SUBPROG.
