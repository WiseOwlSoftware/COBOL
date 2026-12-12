      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_19_3-1
      *> rules: [1989-AR-A.2.19.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.19.3 AR1 (THE LENGTH FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LENTST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-ITEM PIC X(7).
000600 01  WS-NUM  PIC 9(5).
000700 01  WS-LEN  PIC 9(3).
       01  WS-LEN-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900 MAIN-PARA.
001000     COMPUTE WS-LEN = FUNCTION LENGTH("ABCDE").
           MOVE WS-LEN TO WS-LEN-E
001100     DISPLAY WS-LEN-E.
001200     COMPUTE WS-LEN = FUNCTION LENGTH(WS-ITEM).
           MOVE WS-LEN TO WS-LEN-E
001300     DISPLAY WS-LEN-E.
001400     COMPUTE WS-LEN = FUNCTION LENGTH(WS-NUM).
           MOVE WS-LEN TO WS-LEN-E
001500     DISPLAY WS-LEN-E.
001600     EXIT PROGRAM.
       END PROGRAM LENTST.
      *>--- test
      *> id: g85_f36_03
      *> rules: [1989-AR-A.2.19.3-2, 1989-RV-A.2.19.4-1, 1989-RV-A.2.19.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.19.3 AR2 - the DEPENDING item's contents at the
      *> time LENGTH is evaluated are used: REC is measured with
      *> CNT=3 and again after MOVE 7 TO CNT (lines 2 and 3).
      *> §1989:A.2.19.4 RV2 - a group containing a variable
      *> occurrence item is sized as a sending item
      *> (§1985:VI.5.8.4 GR3): GR3a for REC (CNT outside the group),
      *> 4 + 3*5 = 19 then 4 + 7*5 = 39; GR3b for REC2 (K inside the
      *> group), 1 + 2*6 = 13 then 1 + 5*6 = 31 (lines 4 and 5),
      *> never the maximum length (54, 31 only at K=5).
      *> §1989:A.2.19.4 RV1 - an elementary item: LENGTH (HDR) = 4
      *> (line 1). A leg fails if LENGTH uses the maximum occurrence
      *> count or a value fixed at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3603.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT  PIC 99 VALUE 3.
       01  REC.
           05  HDR  PIC X(4).
           05  TBL  OCCURS 1 TO 10 TIMES DEPENDING ON CNT.
               10  E1  PIC X(2).
               10  E2  PIC 9(3).
       01  REC2.
           05  K   PIC 9 VALUE 2.
           05  T2  PIC X(6) OCCURS 1 TO 5 TIMES DEPENDING ON K.
       01  L    PIC 999.
       01  L-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE L = FUNCTION LENGTH (HDR).
           MOVE L TO L-E
           DISPLAY L-E.
           COMPUTE L = FUNCTION LENGTH (REC).
           MOVE L TO L-E
           DISPLAY L-E.
           MOVE 7 TO CNT.
           COMPUTE L = FUNCTION LENGTH (REC).
           MOVE L TO L-E
           DISPLAY L-E.
           COMPUTE L = FUNCTION LENGTH (REC2).
           MOVE L TO L-E
           DISPLAY L-E.
           MOVE 5 TO K.
           COMPUTE L = FUNCTION LENGTH (REC2).
           MOVE L TO L-E
           DISPLAY L-E.
           EXIT PROGRAM.
       END PROGRAM G85F3603.
