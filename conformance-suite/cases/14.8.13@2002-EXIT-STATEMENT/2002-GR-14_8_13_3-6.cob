      *>--- conformance-case
      *> id: 2002-GR-14_8_13_3-6
      *> rules: [2002-GR-14.8.13.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.13.3 GR6 (EXIT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 1.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E
           CALL "SUBP" USING WS-X
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       LINKAGE SECTION.
       01 LX PIC 9.
       PROCEDURE DIVISION USING LX.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "CNT " CNT-E
           ADD 1 TO LX
           EXIT PROGRAM.
           DISPLAY "NOT REACHED".
       END PROGRAM SUBP.
       END PROGRAM MAINP.
