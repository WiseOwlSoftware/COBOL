      *>--- conformance-case
      *> id: GR-8_1_2-2
      *> rules: [GR-8.1.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.1.2 GR2 (Character sets). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.1.2 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. NATBYT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N1 PIC N(1).
000600 01 N4 PIC N(4).
000700 PROCEDURE DIVISION.
000800     IF FUNCTION BYTE-LENGTH(N4) =
000900        4 * FUNCTION BYTE-LENGTH(N1)
001000         DISPLAY "UNIFORM"
001100     ELSE
001200         DISPLAY "VARIES"
001300     END-IF
001400     IF FUNCTION BYTE-LENGTH(N"A1 -") =
001500        4 * FUNCTION BYTE-LENGTH(N1)
001600         DISPLAY "LITERAL UNIFORM"
001700     ELSE
001800         DISPLAY "LITERAL VARIES"
001900     END-IF
002000     IF FUNCTION BYTE-LENGTH(N"A") =
002100        FUNCTION BYTE-LENGTH(N" ")
002200         DISPLAY "SAME-SIZE"
002300     ELSE
002400         DISPLAY "DIFF-SIZE"
002500     END-IF
002600     STOP RUN.
