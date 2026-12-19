      *>--- conformance-case
      *> id: 2002-GR-14_8_40_3-6
      *> rules: [2002-GR-14.8.40.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.40.3 GR6 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: X, Y, Z OF G2 are unedited numeric PIC 99 items
      *> DISPLAYed directly; they must be MOVEd to a numeric-edited item
      *> first. The arithmetic itself is right; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SUBGR6.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  B       PIC 99V9 VALUE 5.0.
000600 01  B-ED    PIC Z9.9.
000700 01  C       PIC S9 VALUE -5.
000800 01  C-ED    PIC -9.
000850 01  N-ED    PIC Z9.
000900 01  G1.
001000     05  X   PIC 99 VALUE 3.
001100     05  Y   PIC 99 VALUE 4.
001200 01  G2.
001300     05  X   PIC 99 VALUE 10.
001400     05  Z   PIC 99 VALUE 20.
001500     05  Y   PIC 99 VALUE 50.
001600 PROCEDURE DIVISION.
001700 MAIN-PARA.
001800     SUBTRACT 1.25 FROM B ROUNDED.
001900     MOVE B TO B-ED.
002000     DISPLAY B-ED.
002100     SUBTRACT 7 FROM C
002200         ON SIZE ERROR DISPLAY "SIZE ERROR"
002300         NOT ON SIZE ERROR DISPLAY "NO SIZE ERROR"
002400     END-SUBTRACT.
002500     MOVE C TO C-ED.
002600     DISPLAY C-ED.
002700     SUBTRACT CORRESPONDING G1 FROM G2.
002800     MOVE X OF G2 TO N-ED.
002810     DISPLAY N-ED.
002900     MOVE Y OF G2 TO N-ED.
002910     DISPLAY N-ED.
003000     MOVE Z OF G2 TO N-ED.
003010     DISPLAY N-ED.
003100     STOP RUN.
