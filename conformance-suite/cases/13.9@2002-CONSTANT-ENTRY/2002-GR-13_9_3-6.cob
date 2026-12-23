      *>--- conformance-case
      *> id: 2002-GR-13_9_3-6
      *> rules: [2002-GR-13.9.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.9.3 GR6 (Constant entry). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONSTLEN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-REC.
000600     05  WS-N    PIC 9 VALUE 2.
000700     05  WS-T    PIC X(3) OCCURS 1 TO 5 DEPENDING ON WS-N.
000800 01  C-LEN CONSTANT AS LENGTH OF WS-REC.
000900 01  WS-OUT      PIC 99.
       01  WS-OUT-E PIC Z9.
001000 PROCEDURE DIVISION.
001100     MOVE C-LEN TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
001200     DISPLAY WS-OUT-E
001300     STOP RUN.
