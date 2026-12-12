      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf11_01
      *> rules: [1985-SR-VI.5.8.3-13]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.3 SR13 - "An INDEXED BY phrase is required if the
      *> subject of this entry, or an entry subordinate to this entry, is
      *> to be referenced by indexing." The program references TA (whose
      *> OCCURS entry names IA), and TB-C, an entry SUBORDINATE to TB
      *> (whose OCCURS entry names IB), by indexing; both forms the rule
      *> grants must be accepted and must reach the right occurrence.
      *> SET IA TO 3 makes IA refer to occurrence 3 (VI.6.23.4 GR3a)
      *> of TA (elements "AA" "BB" "CC" "DD"), so TA (IA) = "CC".
      *> SET IB TO 2: TB-C (IB) is the TB-C of occurrence 2 of TB
      *> (elements "1x" "2y" "3z"), so "y". TA (IA + 1) is relative
      *> indexing (II.4.4.2): occurrence 4 = "DD". A leg fails if
      *> the INDEXED BY entry is refused, or the index addresses another
      *> occurrence or another element size.
      *> The refusal twin is g85_bf11_02.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1101.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  TAV       PIC X(8) VALUE "AABBCCDD".
000600 01  TAR REDEFINES TAV.
000700     05  TA    PIC XX OCCURS 4 TIMES INDEXED BY IA.
000800 01  TBV       PIC X(6) VALUE "1x2y3z".
000900 01  TBR REDEFINES TBV.
001000     05  TB    OCCURS 3 TIMES INDEXED BY IB.
001100         10  TB-N  PIC X.
001200         10  TB-C  PIC X.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     SET IA TO 3.
001600     SET IB TO 2.
001700     DISPLAY "TA=" TA (IA).
001800     DISPLAY "TB-C=" TB-C (IB).
001900     DISPLAY "REL=" TA (IA + 1).
002000     EXIT PROGRAM.
       END PROGRAM G85BF1101.
      *>--- test
      *> id: g85_bf11_02
      *> rules: [1985-SR-VI.5.8.3-13]
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR13 - "An INDEXED BY phrase is required if the
      *> subject of this entry, or an entry subordinate to this entry, is
      *> to be referenced by indexing." TN's OCCURS entry has no INDEXED
      *> BY phrase, yet TN is referenced by indexing (with IA, the
      *> index-name of the other table TA). The rule is violated, so a
      *> 1985 compiler must refuse the reference at line 001300.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1102.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  TAR.
000600     05  TA    PIC X OCCURS 4 TIMES INDEXED BY IA.
000700 01  TNR.
000800     05  TN    PIC X OCCURS 4 TIMES.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     SET IA TO 2.
001200     MOVE "A" TO TA (IA).
001300     MOVE "B" TO TN (IA).
001400     DISPLAY TN (2).
001500     STOP RUN.
      *>--- test
      *> id: pb5979-qualified-index-name-printed-as-written-85
      *> rules: [1985-SR-VI.5.8.3-13]
      *> portable: unverified
      *>---
      *> kb/Work PB5979. A refusal at 85. §1985:VI.5.8.3 SR13 (cite.py:
      *> OK): the index-name, "not being data, cannot be associated with
      *> any data hierarchy", is no identifier, so MOVE X OF T TO Y
      *> (X an index-name) is refused. The refusal names the operand
      *> as the programmer wrote it, 'X OF T' with its words apart,
      *> never the run-together 'XOFT' that a parse node's token text
      *> prints, a name that is not in the program. A compiler whose
      *> refusal prints the glued text fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5979A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 E PIC X OCCURS 3 INDEXED BY X.
       01 Y PIC 9.
       PROCEDURE DIVISION.
       P-1.
           MOVE X OF T TO Y
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_8_3-14
      *> rules: [1985-SR-VI.5.8.3-14]
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR14 (THE OCCURS CLAUSE). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2692 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OCCIX.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  IX PIC 9.
000600 01  TAB.
000700     05  ELT PIC X OCCURS 3 TIMES INDEXED BY IX.
000800 PROCEDURE DIVISION.
000900 P1.
001000     DISPLAY "OK".
001100     STOP RUN.
      *>--- test
      *> id: pb5482-contained-program-text-name
      *> rules: [1985-SR-VI.5.8.3-14]
      *> accept: [85]
      *> files: [pb5482tx.cpy]
      *>---
      *> §1985:IV.4.2.2.1.1 (cite.py --check: OK): "Within a given source
      *> program, but excluding any contained program, the user-defined
      *> words are grouped into the following disjoint sets". The outer
      *> program's data-name PB5482TX is a word of the outer program; the
      *> contained program's COPY pb5482tx names a text-name of the
      *> CONTAINED program, another source program, so no word is in two
      *> sets and the program runs: the outer displays X, the contained
      *> program displays the copied Y (kb/Work PB5482: the text-names are
      *> assigned to the program they stand in).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5482B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PB5482TX PIC X VALUE "X".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY PB5482TX.
           CALL "PB5482C".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5482C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY pb5482tx.
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY PB5482Y.
           EXIT PROGRAM.
       END PROGRAM PB5482C.
       END PROGRAM PB5482B.
      *>--- test
      *> id: pb5482-copy-text-name-as-index-name
      *> rules: [1985-SR-VI.5.8.3-14]
      *> files: [pb5482ix.cpy]
      *> portable: unverified
      *>---
      *> §1985:IV.4.2.2.1.1 (cite.py --check: OK): "All user-defined words,
      *> except segment-numbers and level-numbers, can belong to one and
      *> only one of these disjoint sets." Text-names and library-names are
      *> two of the sets, so a COPY statement's text-name is a user-defined
      *> word of the source program and no other user-defined word of it,
      *> an index-name here (§1985:VI.5.8.3 SR14), may be spelled like it
      *> (§2002:F.2 item 135 lifts the rule: from 2002 they are
      *> system-names). Refused at 85 with COBOL2692, at the index-name
      *> that is the second declaration of the word (kb/Work PB5482).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5482A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE SPACES.
           05 E PIC X OCCURS 3 INDEXED BY PB5482IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET PB5482IX TO 2.
           MOVE "B" TO E (PB5482IX).
           COPY pb5482ix.
           DISPLAY "RAN " T.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_5_8_3-2
      *> rules: [1985-SR-VI.5.8.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.3 SR2 (THE OCCURS CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCQUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  CNT  PIC 9 VALUE 3.
       01  GRP-B.
           05  CNT  PIC 9 VALUE 5.
       01  TBL.
           05  ITEM PIC X OCCURS 1 TO 9 TIMES
                   DEPENDING ON CNT OF GRP-A.
       01  CNT-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO ITEM (1).
           MOVE "B" TO ITEM (2).
           MOVE "C" TO ITEM (3).
           MOVE CNT OF GRP-A TO CNT-E1
           DISPLAY CNT-E1.
           DISPLAY TBL.
           EXIT PROGRAM.
       END PROGRAM OCCQUAL.
      *>--- test
      *> id: g85_bf10_04
      *> rules: [1985-SR-VI.5.8.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.3 SR2 - "Data-name-1 and data-name-2 may be qualified."
      *> DEPENDING ON CNT OF GRP-A (data-name-1) and ASCENDING KEY IS KY OF ENT
      *> (data-name-2) are both qualified; each is ambiguous unqualified (GRP-B
      *> has a CNT, OTHER-G a KY), so a compiler that ignores the qualifier
      *> either refuses the program or binds the wrong item.
      *>   T=[A1B2C3    ] : CNT OF GRP-A is 3, so only that part of the table
      *>                    area is sent (§1985:VI.5.8.4 GR2b, GR3a): TBL is 6
      *>                    long; CNT OF GRP-B (5) would give 10.
      *>   FOUND C=3      : SEARCH ALL on KY OF ENT finds "C" at occurrence 3.
      *>   NOT FOUND      : "D" is occurrence 4, beyond CNT OF GRP-A.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1004.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP-A.
           05  CNT                 PIC 9 VALUE 5.
       01  GRP-B.
           05  CNT                 PIC 9 VALUE 5.
       01  TBL.
           05  ENT OCCURS 1 TO 5 TIMES
                   DEPENDING ON CNT OF GRP-A
                   ASCENDING KEY IS KY OF ENT
                   INDEXED BY IX.
               10  KY              PIC X.
               10  VL              PIC 9.
       01  OTHER-G.
           05  KY                  PIC X VALUE "Z".
       01  W10                     PIC X(10).
       01  VL-E1 PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE "A1B2C3D4E5" TO TBL.
           MOVE 3 TO CNT OF GRP-A.
           MOVE TBL TO W10.
           DISPLAY "T=[" W10 "]".
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN KY OF ENT (IX) = "C"
                   MOVE VL (IX) TO VL-E1
                   DISPLAY "FOUND C=" VL-E1.
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN KY OF ENT (IX) = "D"
                   MOVE VL (IX) TO VL-E1
                   DISPLAY "FOUND D=" VL-E1.
           EXIT PROGRAM.
       END PROGRAM G85BF1004.
      *>--- test
      *> id: w85_pb1018_occurs_key_qualified
      *> rules: [1985-SR-VI.5.8.3-3]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb1018_occurs_key_qualified, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VI.5.8.3 SR3 "║The first specification of data-
      *>     name-2 must be the name of either the entry
      *>     containing"
       IDENTIFICATION DIVISION.
      *> kb/Work PB1018 - an OCCURS KEY data-name is resolved WITH its
      *> qualifiers (ISO 13.18.38.3 SR3; 8.4.2.2.3 SR1). The element E
      *> holds two items named K, so KEY IS K OF B names B's K and only
      *> B's; the key used to be captured as the bare word K and looked
      *> up as the FIRST K under the table (A's), which refused this
      *> legal SEARCH ALL (COBOL1965) and would have keyed on A.
      *> B's K ascends 1 2 3 while A's K descends 9 8 7, so a search
      *> keyed on the wrong K finds nothing at all.
       PROGRAM-ID. PB1018-OCCURS-KEY-QUALIFIED85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 ASCENDING KEY IS K OF B INDEXED BY IX.
             10 A.
                15 K PIC 9.
             10 B.
                15 K PIC 9.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE 9 TO K OF A (1). MOVE 1 TO K OF B (1).
           MOVE 8 TO K OF A (2). MOVE 2 TO K OF B (2).
           MOVE 7 TO K OF A (3). MOVE 3 TO K OF B (3).
           SEARCH ALL E
               AT END DISPLAY "K OF B = 2 NOT-FOUND"
               WHEN K OF B (IX) = 2
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "K OF B = 2 FOUND-AT " N-E
           END-SEARCH.
           SEARCH ALL E
               AT END DISPLAY "K OF B = 8 NOT-FOUND"
               WHEN K OF B (IX) = 8
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "K OF B = 8 FOUND-AT " N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB1018-OCCURS-KEY-QUALIFIED85.
      *>--- test
      *> id: pb2041-occurs-key-subscripted-cites-1985
      *> rules: [1985-SR-VI.5.8.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB2041. §1985:VI.5.8.3 SR4: "Data-name-2 must be
      *> specified without the subscripting normally required", and
      *> §1985:III.2 p69: a data-name in a general format "represents a
      *> word which must not be reference-modified, subscripted, or
      *> qualified unless specifically permitted by the rules of the
      *> format". K(1) below is refused (COBOL2024) naming both; the
      *> message used to close with "the operand shall not be subject
      *> to any OCCURS clauses", false for a key, which lies under the
      *> table's OCCURS by definition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2041K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 ASCENDING KEY K(1) INDEXED BY I.
               10  K PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "P2041K ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: g85_f07_05
      *> rules: [1985-SR-VI.5.8.3-5]
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR5 - "Where both integer-1 and integer-2 are
      *> used, integer-1 must be greater than or equal to zero and
      *> integer-2 must be greater than integer-1." Line 18 writes
      *> OCCURS 4 TO 4: integer-2 equals integer-1, so it is not
      *> greater. A refusal: a compiler that accepts line 18 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0705.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-TBL.
           05  WS-EL  PIC X OCCURS 4 TO 4 TIMES DEPENDING ON WS-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO WS-CNT.
           MOVE "P" TO WS-EL (1).
           MOVE "Q" TO WS-EL (2).
           MOVE "R" TO WS-EL (3).
           DISPLAY "[" WS-TBL "]".
           MOVE 1 TO WS-CNT.
           DISPLAY "[" WS-TBL "]".
           STOP RUN.
      *>--- test
      *> id: g85_f07_06
      *> rules: [1985-SR-VI.5.8.3-5]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.3 SR5 - "integer-1 must be greater than or equal
      *> to zero and integer-2 must be greater than integer-1." OCCURS
      *> 0 TO 3 is the boundary the rule admits (integer-1 equal to
      *> zero, integer-2 greater), so the compiler must accept it.
      *> §1985:VI.5.8.4 GR2b: the number of occurrences is the current
      *> value of WS-CNT; GR3a: WS-CNT is outside the group, so a
      *> reference to WS-TBL uses only that part of the table. With
      *> WS-CNT 3 the group holds the three moved (line 1 "[PQR]"),
      *> with WS-CNT 1 only the first (line 2 "[P]"). A compiler that
      *> refuses integer-1 of zero, or uses the maximum length, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0706.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-TBL.
           05  WS-EL  PIC X OCCURS 0 TO 3 TIMES DEPENDING ON WS-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO WS-CNT.
           MOVE "P" TO WS-EL (1).
           MOVE "Q" TO WS-EL (2).
           MOVE "R" TO WS-EL (3).
           DISPLAY "[" WS-TBL "]".
           MOVE 1 TO WS-CNT.
           DISPLAY "[" WS-TBL "]".
           EXIT PROGRAM.
       END PROGRAM G85F0706.
