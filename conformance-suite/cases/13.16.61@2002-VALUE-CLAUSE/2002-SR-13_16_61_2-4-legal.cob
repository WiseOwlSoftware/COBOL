      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-4-legal
      *> rules: [2002-SR-13.16.61.2-4, 2014-SR-13.18.63.2-4,
      *>    2014-GR-13.18.63.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR4 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALSR4.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-A PIC X(5) VALUE "AB".
000600 01  WS-B PIC A(3) VALUE "XYZ".
000700 01  WS-C PIC X(4) VALUE "1234".
000800 01  WS-G VALUE "HELLO12".
000900     05  G1 PIC X(5).
001000     05  G2 PIC X(3).
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     DISPLAY "[" WS-A "]"
001400     DISPLAY "[" WS-B "]"
001500     DISPLAY "[" WS-C "]"
001600     DISPLAY "[" G1 "][" G2 "]"
001700     DISPLAY "[" WS-G "]"
001800     STOP RUN.
