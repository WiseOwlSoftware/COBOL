      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-3
      *> rules: [2002-GR-7.1.2.3-3, 2014-GR-7.2.2.3-3]
      *> accept: [2002, 2014]
      *> files: [WSDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR3 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. COPYDFLT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 COPY WSDATA.
000550 01  WS-NUM-X PIC X(2).
000600 PROCEDURE DIVISION.
000700     DISPLAY WS-MSG.
000750     MOVE WS-NUM TO WS-NUM-X.
000800     DISPLAY WS-NUM-X.
000900     STOP RUN.
