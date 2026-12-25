      *>--- conformance-case
      *> id: AR-15_53_3-4
      *> rules: [AR-15.53.3-4, FMT-15.53.2]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.53.3 AR4 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:15.53.3 AR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCTIME1.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     LOCALE MY-LOCALE IS SUITE-LOCALE.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-TIME   PIC X(6) VALUE "123045".
001000 01  WS-LEN    PIC 9(4) VALUE ZERO.
001100 PROCEDURE DIVISION.
001200     COMPUTE WS-LEN =
001300         FUNCTION LENGTH (
001400         FUNCTION LOCALE-TIME (WS-TIME MY-LOCALE))
001500     DISPLAY "DONE"
001600     STOP RUN.
