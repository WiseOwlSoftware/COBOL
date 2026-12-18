      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-2
      *> rules: [2002-SR-13.16.23.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.23.2 SR2 (FROM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FROMCAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM      PIC 99    VALUE 7.
000600 01 WS-R1       PIC 9(3).
000700 01 WS-R2       PIC X(5).
000800 SCREEN SECTION.
000900 01 S-1.
001000    05 LINE 1 COLUMN 1 PIC 9(3) FROM WS-NUM.
001100    05 LINE 2 COLUMN 1 PIC X(5) FROM "ABC".
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE WS-NUM TO WS-R1
001500     MOVE "ABC" TO WS-R2
001600     DISPLAY WS-R1
001700     DISPLAY "[" WS-R2 "]"
001800     STOP RUN.
