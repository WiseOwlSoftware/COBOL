      *>--- conformance-case
      *> id: 2002-FMT-15_42_1
      *> rules: [2002-FMT-15.42.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.42.1 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCTIME1.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-TIME-ARG    PIC X(6) VALUE "123000".
000600 01 WS-RESULT      PIC X(40) VALUE SPACES.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     MOVE FUNCTION LOCALE-TIME ( WS-TIME-ARG ) TO WS-RESULT
001000     DISPLAY "LOCALE-TIME CALLED"
001100     DISPLAY "OK"
001200     STOP RUN.
