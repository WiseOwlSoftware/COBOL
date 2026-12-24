      *>--- conformance-case
      *> id: SR-13_18_60_3-10
      *> rules: [SR-13.18.60.3-10, 2014-SR-13.18.60.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR10 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IDXREF.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 IX USAGE INDEX.
000600 01 T.
000700    05 E PIC X OCCURS 5 TIMES INDEXED BY I.
000800 PROCEDURE DIVISION.
000900     MOVE "ABCDE" TO T
001000     SET I TO 3
001100     SET IX TO I
001200     SET I TO 1
001300     DISPLAY E (I)
001400     SET I TO IX
001500     DISPLAY E (I)
001600     IF IX = I
001700         DISPLAY "EQUAL"
001800     ELSE
001900         DISPLAY "NOT EQUAL"
002000     END-IF
002100     SET I UP BY 1
002200     IF IX NOT = I
002300         DISPLAY "DIFFERENT"
002400     ELSE
002500         DISPLAY "STILL EQUAL"
002600     END-IF
002700     DISPLAY E (I)
002800     STOP RUN.
