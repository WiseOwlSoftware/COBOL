      *>--- conformance-case
      *> id: SR-12_4_6_3_3-4
      *> rules: [SR-12.4.6.3.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR4 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. APPLYCMT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 I-O-CONTROL.
000600     APPLY COMMIT ON WS-COUNT.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-COUNT        PIC 9(3) VALUE 0.
       01  WS-COUNT-E PIC ZZ9.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001200     MOVE 5 TO WS-COUNT
001300     COMMIT
           MOVE WS-COUNT TO WS-COUNT-E
001400     DISPLAY "COUNT=" WS-COUNT-E
001500     ADD 1 TO WS-COUNT
001600     COMMIT
           MOVE WS-COUNT TO WS-COUNT-E
001700     DISPLAY "COUNT=" WS-COUNT-E
001800     STOP RUN.
