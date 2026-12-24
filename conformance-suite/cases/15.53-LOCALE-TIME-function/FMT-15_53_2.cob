      *>--- conformance-case
      *> id: FMT-15_53_2
      *> rules: [FMT-15.53.2, DOC-A.4.9-4, RV-15.53.1-p2,
      *>    RV-15.6-T21.47]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.53.2 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LTIME.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-T PIC X(80).
000600 PROCEDURE DIVISION.
000700     MOVE FUNCTION LOCALE-TIME ("134500") TO WS-T
000800     IF WS-T NOT = SPACES
000900        DISPLAY "FORMATTED"
001000     ELSE
001100        DISPLAY "BLANK"
001200     END-IF
001300     STOP RUN.
