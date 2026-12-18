      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2_4-p1
      *> rules: [2002-GR-8.3.1.1.2.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2.4 p1 (System-names). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which device-name, if any, must every 2002
      *> implementation accept (e.g. in SPECIAL-NAMES or DISPLAY UPON),
      *> and to which device does it route output? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DEVNAME.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 DATA DIVISION.
000600 WORKING-STORAGE SECTION.
000700 01 WS-COUNT PIC 9 VALUE 0.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     ADD 2 TO WS-COUNT
001100     DISPLAY "DEVICE OUTPUT " WS-COUNT
001200     DISPLAY "END"
001300     STOP RUN.
