      *>--- conformance-case
      *> id: SR-12_4_6_3_3-6
      *> rules: [SR-12.4.6.3.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR6 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. APPLYCMT.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 I-O-CONTROL.
000600     APPLY COMMIT ON WS-ITEM.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-ITEM PIC X(5) VALUE SPACES.
001000 PROCEDURE DIVISION.
001100     MOVE "FIRST" TO WS-ITEM
001200     COMMIT
001300     DISPLAY WS-ITEM
001400     MOVE "OTHER" TO WS-ITEM
001500     ROLLBACK
001600     DISPLAY WS-ITEM
001700     STOP RUN.
