      *>--- conformance-case
      *> id: 2002-GR-13_14_3-4
      *> rules: [2002-GR-13.14.3-4, 2014-GR-13.16.3-4,
      *>    GR-13.16.4-4, 2002-FMT-13.14.1]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.14.3 GR4 (Data description entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Format 4 value-clause is the content-validation-entry format:
      *> no connective after VALUE/VALUES; before VALID, IS may follow
      *> VALUE, ARE may follow VALUES; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. VALFMT4.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-CODE PIC X VALUE SPACE.
000600     88  CODE-OK VALUES "A" "B" "C" ARE VALID.
000700 PROCEDURE DIVISION.
000800 MAIN-PARA.
000900     MOVE "B" TO WS-CODE
001000     IF CODE-OK
001100         DISPLAY "B IS OK"
001200     ELSE
001300         DISPLAY "B IS NOT OK"
001400     END-IF
001500     MOVE "Z" TO WS-CODE
001600     IF CODE-OK
001700         DISPLAY "Z IS OK"
001800     ELSE
001900         DISPLAY "Z IS NOT OK"
002000     END-IF
002100     SET CODE-OK TO TRUE
002200     DISPLAY "SET GIVES " WS-CODE
002300     STOP RUN.
