      *>--- conformance-case
      *> id: GR-7_3_25_4-1
      *> rules: [GR-7.3.25.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: ADD 1 TO 999 GIVING a PIC 999 item sets the fatal
      *> EC-SIZE-OVERFLOW with checking off, and then 'the implementor
      *> defines whether or not execution will continue'
      *> (§2023:14.6.13.1.3 GR8), so the DISPLAYs after it rest on an
      *> implementor choice.
      *> §2023:7.3.25.4 GR1 (TURN directive). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. TURNDFLT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC 999 VALUE 999.
000600 01 WS-B PIC 999 VALUE 0.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     ADD 1 TO WS-A GIVING WS-B.
001000     IF FUNCTION EXCEPTION-STATUS = SPACES
001100         DISPLAY "NOT RAISED"
001200     ELSE
001300         DISPLAY "RAISED"
001400     END-IF.
001500     DISPLAY "END".
001600     STOP RUN.
