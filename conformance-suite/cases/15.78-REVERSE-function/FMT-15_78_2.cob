      *>--- conformance-case
      *> id: FMT-15_78_2
      *> rules: [FMT-15.78.2, RV-15.6-T21.72, 2014-FMT-15.73.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:15.78.2 (REVERSE function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REVTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-IN  PIC X(5) VALUE "ABCDE".
000600 01 WS-OUT PIC X(5).
000700 01 WS-PAD PIC X(4) VALUE "XY  ".
000800 PROCEDURE DIVISION.
000900     MOVE FUNCTION REVERSE(WS-IN) TO WS-OUT
001000     DISPLAY WS-OUT
001100     DISPLAY "[" FUNCTION REVERSE("AB C") "]"
001200     DISPLAY "[" FUNCTION REVERSE(WS-PAD) "]"
001300     STOP RUN.
