      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_22_4-1
      *> rules: [1985-GR-VI.6.22.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR1 (THE SEARCH STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABC".
           05  ENT PIC X OCCURS 3 TIMES INDEXED BY IX.
       01  FLG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           SET IX TO 1.
           SEARCH ENT AT END DISPLAY "NONE A"
               WHEN ENT (IX) = "Z" DISPLAY "FOUND Z"
           END-SEARCH
           DISPLAY "AFTER A".
           SET IX TO 1.
           SEARCH ENT AT END DISPLAY "NONE B"
               WHEN ENT (IX) = "Z" DISPLAY "FOUND Z".
           DISPLAY "AFTER B".
           SET IX TO 1.
           IF FLG = 1
               SEARCH ENT AT END DISPLAY "NONE C"
                   WHEN ENT (IX) = "Z" DISPLAY "FOUND Z"
           ELSE
               DISPLAY "ELSE"
           END-IF
           DISPLAY "AFTER C".
           SET IX TO 1.
           IF FLG = 1
               SEARCH ENT
                   WHEN ENT (IX) = "Z" DISPLAY "FOUND Z"
           END-IF
           DISPLAY "AFTER D".
           EXIT PROGRAM.
       END PROGRAM SRCHT.
      *>--- test
      *> id: 1985-GR-VI_6_22_4-10
      *> rules: [1985-GR-VI.6.22.4-10]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR10 (THE SEARCH STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHFG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELT PIC X OCCURS 4 TIMES INDEXED BY IX.
       01  K PIC 9 VALUE 0.
       01  N PIC 9 VALUE 0.
       01  FLAG PIC X VALUE "Y".
       01  K-E PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO TBL.
           PERFORM NOTHING-PARA VARYING IX FROM 1 BY 1 UNTIL IX > 4.
           SEARCH ELT
               AT END DISPLAY "S1 AT END"
               WHEN ELT (IX) = "A" DISPLAY "S1 A"
               WHEN ELT (IX) = "B" DISPLAY "S1 B"
           END-SEARCH.
           SET IX TO 1.
           SEARCH ELT VARYING K
               AT END DISPLAY "S2 AT END"
               WHEN ELT (IX) = "Z" DISPLAY "S2 Z"
               WHEN ELT (IX) = "C" SET N TO IX
                                   MOVE K TO K-E
                                   MOVE N TO N-E
                                   DISPLAY "S2 C " K-E " " N-E
           END-SEARCH.
           SET IX TO 2.
           SEARCH ELT
               AT END DISPLAY "S3 AT END"
               WHEN ELT (IX) = "B" DISPLAY "S3 FIRST"
               WHEN ELT (IX) = "B" DISPLAY "S3 SECOND"
           END-SEARCH.
           SET IX TO 1.
           SEARCH ELT
               AT END DISPLAY "S4 AT END"
               WHEN ELT (IX) = "Q" DISPLAY "S4 Q"
               WHEN ELT (IX) = "R" DISPLAY "S4 R"
           END-SEARCH.
           PERFORM NOTHING-PARA VARYING IX FROM 3 BY -1 UNTIL IX < 1.
           SEARCH ELT
               AT END DISPLAY "S5 AT END"
               WHEN FLAG = "Y" DISPLAY "S5 WHEN"
               WHEN FLAG = "N" DISPLAY "S5 SECOND"
           END-SEARCH.
           EXIT PROGRAM.
       NOTHING-PARA.
           EXIT.
       END PROGRAM SRCHFG.
      *>--- test
      *> id: 1985-GR-VI_6_22_4-2
      *> rules: [1985-GR-VI.6.22.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR2 (THE SEARCH STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-INIT PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-INIT.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 3.
           SEARCH ELT AT END DISPLAY "NOT FOUND B"
               WHEN ELT (IX) = "B" DISPLAY "FOUND B".
           SET IX TO 3.
           SEARCH ELT AT END DISPLAY "NOT FOUND D"
               WHEN ELT (IX) = "D" SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND D AT " N-E.
           EXIT PROGRAM.
       END PROGRAM SRCH1.
      *>--- test
      *> id: 1985-GR-VI_6_22_4-3
      *> rules: [1985-GR-VI.6.22.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR3 (THE SEARCH STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-VALUES.
           05  FILLER PIC X(4) VALUE "10AA".
           05  FILLER PIC X(4) VALUE "20BB".
           05  FILLER PIC X(4) VALUE "30CC".
           05  FILLER PIC X(4) VALUE "40DD".
       01  TBL REDEFINES TBL-VALUES.
           05  ENT OCCURS 4 TIMES
                   ASCENDING KEY IS ENT-KEY
                   INDEXED BY IX.
               10  ENT-KEY  PIC 99.
               10  ENT-DATA PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 30
                   DISPLAY ENT-DATA (IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN ENT-KEY (IX) = 25
                   DISPLAY ENT-DATA (IX)
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM SRCHALL.
      *>--- test
      *> id: g85_bf15_05
      *> rules: [1985-GR-VI.6.22.4-4, 1985-GR-VI.6.22.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR4 - SEARCH ALL ignores the initial index
      *> setting; when all WHEN conditions can be satisfied "the index
      *> indicates an occurrence that allows the conditions to be
      *> satisfied, and control passes to imperative-statement-2, if
      *> specified, or to the next executable sentence if the NEXT
      *> SENTENCE phrase is specified"; when they cannot, control goes
      *> to the AT END imperative, or to the end of the SEARCH without
      *> AT END (the final index is not predictable, so it is never
      *> shown). §1985:VI.6.22.4 GR5 - after imperative-statement-1 or
      *> -2 not ending in GO TO, control passes to the end of the
      *> SEARCH; one ending in GO TO transfers there instead.
      *> Table keys (K1,K2) ascending: 11A 12B 21C 23D 35E.
      *> S1 IX preset 5; K1=2 AND K2=1 -> FOUND C, IX=3, then S1 END
      *> S2 condition-name K1-TWO AND K2 = W + 2 (W=1) -> FOUND D, IX=4
      *> S3 K1=2 AND K2=2 none -> AT END, then S3 END
      *> S4 K1=4 none, no AT END -> only S4 END
      *> S5 K1=1 AND K2=2 NEXT SENTENCE (inside IF) -> the MOVE "X" of
      *>    the same sentence is skipped: FLG=N, IX=2
      *> S6 K1=3 AND K2=5 -> FOUND E then GO TO S6-OUT: the DISPLAY
      *>    after END-SEARCH is not executed, S6 OUT is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1505.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-VALS PIC X(15) VALUE "11A12B21C23D35E".
       01  TBL REDEFINES TBL-VALS.
           05  ENT OCCURS 5 TIMES
                   ASCENDING KEY IS K1 K2
                   INDEXED BY IX.
               10  K1  PIC 9.
                   88  K1-TWO VALUE 2.
               10  K2  PIC 9.
               10  VL  PIC X.
       01  W    PIC 9 VALUE 1.
       01  N    PIC 9 VALUE 0.
       01  FLG  PIC X VALUE SPACE.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       S1-PARA.
           SET IX TO 5.
           SEARCH ALL ENT
               AT END DISPLAY "S1 AT END"
               WHEN K1 (IX) = 2 AND K2 (IX) = 1
                   DISPLAY "S1 FOUND " VL (IX)
           END-SEARCH
           SET N TO IX
           MOVE N TO N-E
           DISPLAY "S1 IX=" N-E
           DISPLAY "S1 END".
       S2-PARA.
           SET IX TO 1.
           SEARCH ALL ENT
               AT END DISPLAY "S2 AT END"
               WHEN K1-TWO (IX) AND K2 (IX) = W + 2
                   DISPLAY "S2 FOUND " VL (IX)
           END-SEARCH.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY "S2 IX=" N-E.
       S3-PARA.
           SEARCH ALL ENT
               AT END DISPLAY "S3 AT END"
               WHEN K1 (IX) = 2 AND K2 (IX) = 2
                   DISPLAY "S3 FOUND " VL (IX)
           END-SEARCH
           DISPLAY "S3 END".
       S4-PARA.
           SEARCH ALL ENT
               WHEN K1 (IX) = 4
                   DISPLAY "S4 FOUND " VL (IX)
           END-SEARCH
           DISPLAY "S4 END".
       S5-PARA.
           MOVE "N" TO FLG.
           IF W = 1
               SEARCH ALL ENT
                   AT END MOVE "A" TO FLG
                   WHEN K1 (IX) = 1 AND K2 (IX) = 2
                       NEXT SENTENCE
           ELSE
               MOVE "E" TO FLG
           END-IF
           MOVE "X" TO FLG.
           SET N TO IX.
           MOVE N TO N-E
           DISPLAY "S5 FLG=" FLG " IX=" N-E.
       S6-PARA.
           SEARCH ALL ENT
               AT END DISPLAY "S6 AT END"
               WHEN K1 (IX) = 3 AND K2 (IX) = 5
                   DISPLAY "S6 FOUND " VL (IX)
                   GO TO S6-OUT
           END-SEARCH
           DISPLAY "S6 NOT REACHED".
       S6-OUT.
           DISPLAY "S6 OUT".
           EXIT PROGRAM.
       END PROGRAM G85BF1505.
      *>--- test
      *> id: g85_bf15_06
      *> rules: [1985-GR-VI.6.22.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR5 - "After execution of
      *> imperative-statement-1 or imperative-statement-2, that does
      *> not terminate with a GO TO statement, control passes to the
      *> end of the SEARCH statement."
      *> Format 1 (serial) over E = "ABC":
      *> F1 two WHENs both true at "B": only the first imperative runs,
      *>    then control is at the end of the SEARCH: F1 WHEN-1, F1 END
      *> F2 no match: AT END imperative, then the end: F2 AT END, F2 END
      *> F3 the AT END imperative ends in GO TO F3-OUT: F3 AT END then
      *>    F3 OUT; the DISPLAY after END-SEARCH is not executed
      *> F4 WHEN imperative ends in GO TO F4-OUT: F4 WHEN, F4 OUT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1506.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(3) VALUE "ABC".
       01  T REDEFINES T-VALS.
           05  E PIC X OCCURS 3 TIMES INDEXED BY I.
       PROCEDURE DIVISION.
       F1-PARA.
           SET I TO 1.
           SEARCH E
               AT END DISPLAY "F1 AT END"
               WHEN E (I) = "B" DISPLAY "F1 WHEN-1"
               WHEN E (I) = "B" DISPLAY "F1 WHEN-2"
           END-SEARCH
           DISPLAY "F1 END".
       F2-PARA.
           SET I TO 1.
           SEARCH E
               AT END DISPLAY "F2 AT END"
               WHEN E (I) = "Z" DISPLAY "F2 WHEN"
           END-SEARCH
           DISPLAY "F2 END".
       F3-PARA.
           SET I TO 1.
           SEARCH E
               AT END DISPLAY "F3 AT END"
                   GO TO F3-OUT
               WHEN E (I) = "Z" DISPLAY "F3 WHEN"
           END-SEARCH
           DISPLAY "F3 NOT REACHED".
       F3-OUT.
           DISPLAY "F3 OUT".
       F4-PARA.
           SET I TO 1.
           SEARCH E
               AT END DISPLAY "F4 AT END"
               WHEN E (I) = "C" DISPLAY "F4 WHEN"
                   GO TO F4-OUT
           END-SEARCH
           DISPLAY "F4 NOT REACHED".
       F4-OUT.
           DISPLAY "F4 OUT".
           EXIT PROGRAM.
       END PROGRAM G85BF1506.
      *>--- test
      *> id: w85_l1_search_all_index_and_others
      *> rules: [1985-GR-VI.6.22.4-6]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_search_all_index_and_others, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1985:VI.6.22.4 GR6 "║In format 2, the index-name that
      *>     is used for the search operation is the"
      *> ISO §2023:14.9.37.4 GR8 — "The search index is the index referenced
      *> by the first (or only) index-name specified in the INDEXED
      *> phrase in the OCCURS clause associated with identifier-1. Any
      *> other indexes associated with identifier-1 remain unchanged by
      *> the search operation."
      *> WS-KE is INDEXED BY KX KY with ASCENDING KEY IS WS-K holding
      *> 01, 03, 05, 07, 09 — GR5 a) satisfied, GR5 b) vacuous. KX is
      *> pre-set to 5 and KY to 2, and the WHEN names 07, which exactly
      *> one occurrence holds.
      *>   G8-KX=4  KX is the search index. Exactly one setting
      *>            satisfies the WHEN, so GR7 does not apply and GR9's
      *>            success clause routes to GR1a, which leaves the
      *>            search index at the satisfying occurrence — 4. The
      *>            pre-set 5 is not the answer, which also shows GR9's
      *>            "The initial setting of the search index is
      *>            ignored" being honoured.
      *>   G8-KY=2  KY is another index of identifier-1 and Format 2
      *>            has no VARYING phrase that could reach it, so it
      *>            still holds the 2 it was set to.
      *> §2023:14.9.37.3 SR8 is respected: data-name-1 is subscripted by the
      *> FIRST index-name associated with identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRA885.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-KE OCCURS 5 TIMES
             ASCENDING KEY IS WS-K INDEXED BY KX KY.
             10 WS-K PIC 9(2).
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-K (1).
           MOVE 3 TO WS-K (2).
           MOVE 5 TO WS-K (3).
           MOVE 7 TO WS-K (4).
           MOVE 9 TO WS-K (5).
           SET KX TO 5.
           SET KY TO 2.
           SEARCH ALL WS-KE
               AT END DISPLAY "G8=ATEND"
               WHEN WS-K(KX) = 7
                   SET WS-A TO KX
                   DISPLAY "G8=FOUND"
           END-SEARCH.
           SET WS-B TO KY.
           MOVE WS-A TO WS-A-E
           DISPLAY "G8-KX=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "G8-KY=" WS-B-E.
           EXIT PROGRAM.
       END PROGRAM L1SRA885.
      *>--- test
      *> id: w85_l1_search_index_default
      *> rules: [1985-GR-VI.6.22.4-7]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_search_index_default,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:VI.6.22.4 GR7 "║In format 1, if the VARYING
      *>     phrase is not used, the index-name that is"
      *> ISO §2023:14.9.37.4 GR3a — "If the VARYING phrase is not
      *> specified, the search index is the index referenced by the
      *> first (or only) index-name specified in the INDEXED phrase in
      *> the OCCURS clause associated with identifier-1", together with
      *> GR3's closing sentence: "Only the data item and indexes
      *> indicated are varied by the search operation. All other indexes
      *> associated with identifier-1 are unchanged by the search
      *> operation."
      *> The table is INDEXED BY IX1 IX2 IX3 and holds 1..5. IX1 starts
      *> at 1, IX2 at 5, IX3 at 3, and no VARYING phrase is written.
      *> GR3a makes IX1 the search index; GR4 scans serially from 1 and
      *> occurrence 4 satisfies the WHEN, so GR1a leaves IX1 at 4. IX2
      *> and IX3 are untouched. The legs are distinguishable: had IX2
      *> been the search index the scan would have started at
      *> occurrence 5 (value 5, not 4) and run off the end to AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRIDX85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1 IX2 IX3.
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01 WS-C PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       01  WS-C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           SET IX1 TO 1.
           SET IX2 TO 5.
           SET IX3 TO 3.
           SEARCH WS-E
               AT END DISPLAY "G3=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
                   DISPLAY "G3=FOUND"
           END-SEARCH.
           SET WS-B TO IX2.
           SET WS-C TO IX3.
           MOVE WS-A TO WS-A-E
           DISPLAY "G3-IX1=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "G3-IX2=" WS-B-E.
           MOVE WS-C TO WS-C-E
           DISPLAY "G3-IX3=" WS-C-E.
           EXIT PROGRAM.
       END PROGRAM L1SRIDX85.
      *>--- test
      *> id: g85_bf15_07
      *> rules: [1985-GR-VI.6.22.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR8 - format 1 VARYING. E1 = 1 2 3 4 5,
      *> INDEXED BY IA IB; E2 INDEXED BY JX; each search looks for 4.
      *> V2 VARYING IB (an index of E1's own INDEXED BY): "that
      *>    index-name is used for this search"; IA preset 1, IB preset
      *>    2 -> IB=04, IA unchanged 01
      *> V3 VARYING JX (another table's index): IA, the first index of
      *>    E1, is used; JX "is incremented by the same amount as,
      *>    and at the same time as" IA: IA 1 -> 4, JX 2 -> 5; IB
      *>    untouched 03
      *> V4 VARYING XD (index data item, set from IA at occurrence 2):
      *>    incremented with IA: IA 1 -> 4, XD from 2 -> 5, read back
      *>    through SET IB TO XD
      *> V5 VARYING N (integer item, not an index data item):
      *>    "incremented by the value one at the same time": IA 2 -> 4,
      *>    N 7 -> 9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1507.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1-VALS PIC X(5) VALUE "12345".
       01  T1 REDEFINES T1-VALS.
           05  E1 PIC 9 OCCURS 5 TIMES INDEXED BY IA IB.
       01  T2-VALS PIC X(5) VALUE "00000".
       01  T2 REDEFINES T2-VALS.
           05  E2 PIC 9 OCCURS 5 TIMES INDEXED BY JX.
       01  XD  USAGE IS INDEX.
       01  N   PIC 99 VALUE 0.
       01  KA  PIC 99 VALUE 0.
       01  KB  PIC 99 VALUE 0.
       01  KJ  PIC 99 VALUE 0.
       01  KA-E PIC Z9.
       01  KB-E PIC Z9.
       01  KJ-E PIC Z9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       V2-PARA.
           SET IA TO 1.
           SET IB TO 2.
           SEARCH E1 VARYING IB
               AT END DISPLAY "V2 AT END"
               WHEN E1 (IB) = 4 DISPLAY "V2 FOUND"
           END-SEARCH.
           SET KA TO IA.
           SET KB TO IB.
           MOVE KA TO KA-E
           MOVE KB TO KB-E
           DISPLAY "V2 IA=" KA-E " IB=" KB-E.
       V3-PARA.
           SET IA TO 1.
           SET IB TO 3.
           SET JX TO 2.
           SEARCH E1 VARYING JX
               AT END DISPLAY "V3 AT END"
               WHEN E1 (IA) = 4 DISPLAY "V3 FOUND"
           END-SEARCH.
           SET KA TO IA.
           SET KB TO IB.
           SET KJ TO JX.
           MOVE KA TO KA-E
           MOVE KB TO KB-E
           MOVE KJ TO KJ-E
           DISPLAY "V3 IA=" KA-E " IB=" KB-E " JX=" KJ-E.
       V4-PARA.
           SET IA TO 2.
           SET XD TO IA.
           SET IA TO 1.
           SEARCH E1 VARYING XD
               AT END DISPLAY "V4 AT END"
               WHEN E1 (IA) = 4 DISPLAY "V4 FOUND"
           END-SEARCH.
           SET KA TO IA.
           SET IB TO XD.
           SET KB TO IB.
           MOVE KA TO KA-E
           MOVE KB TO KB-E
           DISPLAY "V4 IA=" KA-E " XD=" KB-E.
       V5-PARA.
           MOVE 7 TO N.
           SET IA TO 2.
           SEARCH E1 VARYING N
               AT END DISPLAY "V5 AT END"
               WHEN E1 (IA) = 4 DISPLAY "V5 FOUND"
           END-SEARCH.
           SET KA TO IA.
           MOVE KA TO KA-E
           MOVE N TO N-E
           DISPLAY "V5 IA=" KA-E " N=" N-E.
           EXIT PROGRAM.
       END PROGRAM G85BF1507.
      *>--- test
      *> id: 1985-GR-VI_6_22_4-9
      *> rules: [1985-GR-VI.6.22.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.4 GR9 (THE SEARCH STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(3) VALUE "ABC".
       01  T REDEFINES T-VALS.
           05  E PIC X OCCURS 3 TIMES INDEXED BY I.
       01  W-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET I TO 1.
           IF W-FLAG = 1
               SEARCH E
                   AT END DISPLAY "NOT FOUND"
                   WHEN E (I) = "Z" DISPLAY "FOUND"
               END-SEARCH
               DISPLAY "AFTER"
           ELSE
               DISPLAY "ELSE"
           END-IF.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM SRCHEND.
      *>--- test
      *> id: 1985-SR-VI_6_22_3-1
      *> rules: [1985-SR-VI.6.22.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.22.3 SR1 (THE SEARCH STATEMENT). A refusal: the rule
      *> forbids line 10 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2075 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL VALUE "ABC".
           05  ENT PIC X OCCURS 3 TIMES.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P1.
           SEARCH ENT VARYING N
               AT END DISPLAY "NOT FOUND"
               WHEN ENT (N) = "B" DISPLAY "FOUND".
           STOP RUN.
      *>--- test
      *> id: w85_1985-SR-VI_6_22_3-1
      *> rules: [1985-SR-VI.6.22.3-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.22.3 SR1 (THE SEARCH STATEMENT): "In both
      *>   formats 1 and 2, identifier-1 must not be
      *>   subscripted or reference modified, but its
      *>   description must contain an OCCURS clause including
      *>   an INDEXED BY phrase." The legal form: identifier-1
      *>   is the table element ENT, written without a
      *>   subscript, whose OCCURS clause names INDEXED BY IX;
      *>   "The description of identifier-1 in format 2 must
      *>   also contain the KEY IS phrase in its OCCURS
      *>   clause." ENT carries ASCENDING KEY IS ENT-K, so
      *>   both SEARCH (format 1) and SEARCH ALL (format 2)
      *>   are legal.
      *> Derivation: the table holds the keys 1 2 3 with the
      *>   values A B C. The key 2 is the second element, so
      *>   the serial and the binary search both find it and
      *>   display the value B. The key 7 is in no element:
      *>   the serial search steps on ("If none of the
      *>   conditions is satisfied, the index-name for
      *>   identifier-1 is incremented to obtain reference to
      *>   the next occurrence." §1985:VI.6.22.4 GR2b) past
      *>   the last element, and the binary search finds none
      *>   ("control is passed to imperative-statement-1 of
      *>   the AT END phrase, when specified" §1985:VI.6.22.4
      *>   GR4), so the AT END phrase of each search is
      *>   executed. The keys are numeric, so no collating
      *>   sequence is read.
      *> How it can fail: a compiler that rejects the
      *>   unsubscripted subject, or searches the wrong
      *>   element or reaches no end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85SEARCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  RAW.
           05  FILLER PIC X(6) VALUE "1A2B3C".
       01  TBL REDEFINES RAW.
           05  ENT OCCURS 3 TIMES ASCENDING KEY IS ENT-K
                   INDEXED BY IX.
               10  ENT-K PIC 9.
               10  ENT-V PIC X.
       01  WANT  PIC 9 VALUE 2.
       01  MISS  PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET IX TO 1.
           SEARCH ENT
               AT END DISPLAY "SERIAL NOT FOUND"
               WHEN ENT-K (IX) = WANT DISPLAY "SERIAL " ENT-V (IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "BINARY NOT FOUND"
               WHEN ENT-K (IX) = WANT DISPLAY "BINARY " ENT-V (IX)
           END-SEARCH.
           SET IX TO 1.
           SEARCH ENT
               AT END DISPLAY "SERIAL NOT FOUND"
               WHEN ENT-K (IX) = MISS DISPLAY "SERIAL " ENT-V (IX)
           END-SEARCH.
           SEARCH ALL ENT
               AT END DISPLAY "BINARY NOT FOUND"
               WHEN ENT-K (IX) = MISS DISPLAY "BINARY " ENT-V (IX)
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM W85SEARCH.
