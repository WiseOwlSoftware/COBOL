      *>--- conformance-case
      *> id: 2002-GR-8_8_4_1_1-p4
      *> rules: [2002-GR-8.8.4.1.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.4.1.1 p4 (Simple conditions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GRPCMP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 G.
000600    05 G-N PIC 9(3) VALUE 5.
000700    05 G-X PIC X(2) VALUE "AB".
000800 01 W-A PIC A(4) VALUE "AB".
000900 PROCEDURE DIVISION.
001000     IF G = "005AB"
001100         DISPLAY "GROUP EQUAL"
001200     ELSE
001300         DISPLAY "GROUP NOT EQUAL"
001400     END-IF
001500     IF G = "005AB  "
001600         DISPLAY "PADDED EQUAL"
001700     ELSE
001800         DISPLAY "PADDED NOT EQUAL"
001900     END-IF
002000     IF W-A = "AB"
002100         DISPLAY "ALPHA EQUAL"
002200     ELSE
002300         DISPLAY "ALPHA NOT EQUAL"
002400     END-IF
002500     STOP RUN.
