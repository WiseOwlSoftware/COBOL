      *>--- conformance-case
      *> id: GR-14_9_39_4-19
      *> rules: [GR-14.9.39.4-19, 2014-GR-14.9.35.3-19, GR-14.7.5-8,
      *>    2014-GR-14.7.4-9, 2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR19 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.39.4 GR19) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ADDRESS CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-EL PIC X OCCURS 10 TIMES.
       01 P0 USAGE POINTER.
       01 P1 USAGE POINTER.
       01 N  PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ADDR-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ADDRESS.
       ADDR-ERR-P.
           DISPLAY "EXCEPTION"
           RESUME NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET P0 TO ADDRESS OF WS-EL (1)
           SET P1 TO P0
           SET P1 UP BY N / 2
           IF P1 = P0
               DISPLAY "UNCHANGED"
           ELSE
               DISPLAY "MOVED"
           END-IF
           STOP RUN.
