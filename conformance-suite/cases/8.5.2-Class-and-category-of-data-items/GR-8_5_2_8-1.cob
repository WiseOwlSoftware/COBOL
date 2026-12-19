      *>--- conformance-case
      *> id: GR-8_5_2_8-1
      *> rules: [GR-8.5.2.8-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.8 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IDXCAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 TBL VALUE "ABCDE".
000600    05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
000700 01 IDX USAGE INDEX.
000800 01 GRP USAGE INDEX.
000900    05 G1.
001000    05 G2.
001100 01 N PIC 9.
       01  N-E PIC X.
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     SET IX TO 3
001500     SET IDX TO IX
001600     SET IX TO 4
001700     SET G2 TO IX
001800     SET IX TO 1
001900     SET IX TO IDX
002000     SET N TO IX
           MOVE N TO N-E
002100     DISPLAY N-E
002200     DISPLAY E (IX)
002300     SET IX TO G2
002400     SET N TO IX
           MOVE N TO N-E
002500     DISPLAY N-E
002600     DISPLAY E (IX)
002700     STOP RUN.
