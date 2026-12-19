      *>--- conformance-case
      *> id: GR-8_5_4-2
      *> rules: [GR-8.5.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.4 GR2 (Data description and representation). An
      *> output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ZLEN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N PIC 9 VALUE 0.
000600 01 L PIC 999.
000700 01 G.
000800    05 T PIC XX OCCURS 0 TO 5 TIMES DEPENDING ON N.
       01  L-E PIC ZZ9.
000900 PROCEDURE DIVISION.
001000     MOVE FUNCTION LENGTH(G) TO L
           MOVE L TO L-E
001100     DISPLAY L-E
001200     MOVE 3 TO N
001300     MOVE FUNCTION LENGTH(G) TO L
           MOVE L TO L-E
001400     DISPLAY L-E
001500     STOP RUN.
