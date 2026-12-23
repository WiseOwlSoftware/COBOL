      *>--- conformance-case
      *> id: RV-15_66_4-1
      *> rules: [RV-15.66.4-1, AR-15.66.3-3, 2014-AR-15.61.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:15.66.4 RV1 (NATIONAL-OF function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATOF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-ALPHA PIC X(5) VALUE "HELLO".
000600 01 WS-LEN   PIC 9(4).
       01  WS-LEN-E PIC ZZZ9.
000700 PROCEDURE DIVISION.
000800     MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(WS-ALPHA))
000900       TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
001000     DISPLAY WS-LEN-E
001100     MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF("ABC"))
001200       TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
001300     DISPLAY WS-LEN-E
001400     STOP RUN.
