      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_5_8_2
      *> rules: [1985-FMT-VI.5.8.2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.2 (THE OCCURS CLAUSE). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the witness-drafting pass (a rule the audit never
      *> drafted) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCURS1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FIXED.
           05  WS-CELL         PIC X(2) OCCURS 4 TIMES.
       01  WS-BARE.
           05  WS-DIGIT        PIC 9 OCCURS 3.
       01  WS-KEYED.
           05  WS-ENTRY        OCCURS 4 TIMES
                               ASCENDING KEY IS WS-CODE
                               DESCENDING KEY WS-RANK WS-SEQ
                               INDEXED BY IX-A IX-B.
               10  WS-CODE     PIC X(2).
               10  WS-RANK     PIC 9.
               10  WS-SEQ      PIC 9.
               10  WS-NAME     PIC X(3).
       01  WS-COUNT            PIC 9 VALUE 2.
       01  WS-VAR.
           05  WS-HEAD         PIC X(2) VALUE "H:".
           05  WS-ITEM         OCCURS 1 TO 5 TIMES
                               DEPENDING ON WS-COUNT
                               ASCENDING KEY IS WS-ITEM-KEY
                               INDEXED BY IX-V.
               10  WS-ITEM-KEY PIC X.
               10  WS-ITEM-VAL PIC X.
       01  WS-DIGIT-E1 PIC X.
       01  WS-RANK-E1 PIC X.
       01  WS-SEQ-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AABBCCDD" TO WS-FIXED.
           DISPLAY WS-CELL (3).
           MOVE "123" TO WS-BARE.
           MOVE WS-DIGIT (2) TO WS-DIGIT-E1
           DISPLAY WS-DIGIT-E1.
           MOVE "AA91ONEBB52TWOCC51TRIDD10FOR" TO WS-KEYED.
           SET IX-A TO 2.
           DISPLAY WS-NAME (IX-A).
           SET IX-B TO IX-A.
           SET IX-B UP BY 2.
           MOVE WS-RANK (IX-B) TO WS-RANK-E1
           MOVE WS-SEQ (IX-B) TO WS-SEQ-E1
           DISPLAY WS-CODE (IX-B) WS-RANK-E1 WS-SEQ-E1.
           SEARCH ALL WS-ENTRY
               AT END DISPLAY "NOT FOUND"
               WHEN WS-CODE (IX-A) = "CC"
                   DISPLAY WS-NAME (IX-A).
           MOVE 5 TO WS-COUNT.
           MOVE "H:AaBbCcDdEe" TO WS-VAR.
           DISPLAY WS-VAR "|".
           SEARCH ALL WS-ITEM
               AT END DISPLAY "NOT FOUND"
               WHEN WS-ITEM-KEY (IX-V) = "D"
                   DISPLAY WS-ITEM-VAL (IX-V).
           MOVE 2 TO WS-COUNT.
           DISPLAY WS-VAR "|".
           SET IX-V TO 2.
           DISPLAY WS-ITEM (IX-V).
           EXIT PROGRAM.
       END PROGRAM OCCURS1.
      *>--- test
      *> id: 1985-GR-VI_5_8_4-2
      *> rules: [1985-GR-VI.5.8.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.4 GR2 (THE OCCURS CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC1.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  K PIC 9 VALUE 4.
       01  G.
           05  E PIC X OCCURS 3 TIMES.
       01  H.
           05  U PIC X OCCURS 1 TO 5 TIMES DEPENDING ON K
                   INDEXED BY UX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO G.
           DISPLAY E (1) E (2) E (3).
           DISPLAY E (3).
           MOVE "VWXY" TO H.
           DISPLAY "[" H "]".
           PERFORM P-FIND.
           MOVE 2 TO K.
           DISPLAY "[" H "]".
           PERFORM P-FIND.
           EXIT PROGRAM.
       P-FIND.
           SET UX TO 1.
           SEARCH U
               AT END DISPLAY "X NOT AN OCCURRENCE"
               WHEN U (UX) = "X" DISPLAY "X IS AN OCCURRENCE".
       END PROGRAM OCC1.
      *>--- test
      *> id: 1985-GR-VI_5_8_4-3
      *> rules: [1985-GR-VI.5.8.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.4 GR3 (THE OCCURS CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODOGRP.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  K               PIC 9 VALUE 2.
       77  W1              PIC X(6).
       77  W2              PIC X(5).
       01  G.
           05  N           PIC 9.
           05  T           PIC X OCCURS 1 TO 5 TIMES
                           DEPENDING ON N.
       01  H.
           05  U           PIC X OCCURS 1 TO 5 TIMES
                           DEPENDING ON K.
       PROCEDURE DIVISION.
       P1.
           MOVE 2 TO N.
           MOVE "3ABCDE" TO G.
           MOVE G TO W1.
           DISPLAY "[" W1 "]".
           MOVE "VWXYZ" TO H.
           MOVE H TO W2.
           DISPLAY "[" W2 "]".
           EXIT PROGRAM.
       END PROGRAM ODOGRP.
      *>--- test
      *> id: pb5776_string_odo_group_receiver_maximum_length
      *> rules: [1985-GR-VI.5.8.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5776 - §1985:VI.5.8.4 GR3b: when a group holding an OCCURS DEPENDING ON table whose object (data-name-1)
      *> is inside the group is a receiving item, "the maximum length of the group will be used" (§2023:13.18.38.4 GR8b
      *> the same). §1985:VI.6.25.4 GR1 makes identifier-3 the receiving item, GR4a moves characters with no space filling
      *> and GR8 changes only the positions referenced. H holds "5*****" (6 positions at the maximum), HN is then 1, and
      *> STRING "ab" at pointer 2 stores into positions 2 and 3 of the 6, so there is no overflow, H is "5ab***" and
      *> the pointer is 4. A table read at its current extent (2 positions) overflowed and blanked the rest.
      *> The second STRING sends 6 characters from pointer 2 into the 5 positions left: that overflows by GR8a, stores
      *> the first 5 characters ("5abcde") and leaves the pointer at 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5776A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 HN PIC 9.
          05 HE PIC X OCCURS 1 TO 5 TIMES DEPENDING ON HN.
       01 PTR PIC 99.
       01  PTR-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO HN.
           MOVE "5*****" TO H.
           MOVE 1 TO HN.
           MOVE 2 TO PTR.
           STRING "ab" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "A OVERFLOW"
               NOT ON OVERFLOW DISPLAY "A NO OVERFLOW"
           END-STRING.
           MOVE 5 TO HN.
           MOVE PTR TO PTR-E
           DISPLAY "A H=[" H "] PTR=" PTR-E.
           MOVE "5*****" TO H.
           MOVE 1 TO HN.
           MOVE 2 TO PTR.
           STRING "abcdef" DELIMITED BY SIZE INTO H WITH POINTER PTR
               ON OVERFLOW DISPLAY "B OVERFLOW"
               NOT ON OVERFLOW DISPLAY "B NO OVERFLOW"
           END-STRING.
           MOVE 5 TO HN.
           MOVE PTR TO PTR-E
           DISPLAY "B H=[" H "] PTR=" PTR-E.
           EXIT PROGRAM.
       END PROGRAM PB5776A.
      *>--- test
      *> id: 1985-GR-VI_5_8_4-4
      *> rules: [1985-GR-VI.5.8.4-4]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.4 GR4 (THE OCCURS CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCKEY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  N PIC 9.
       01  T-TAB.
           05  T-ENT OCCURS 7 TIMES
                   ASCENDING KEY IS T-K1
                   DESCENDING KEY IS T-K2
                   INDEXED BY IX.
               10  T-K1 PIC X.
               10  T-K2 PIC S9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO T-K1 (1) T-K1 (2) T-K1 (3).
           MOVE "B" TO T-K1 (4) T-K1 (5) T-K1 (6).
           MOVE "C" TO T-K1 (7).
           MOVE 1 TO T-K2 (1) T-K2 (4) T-K2 (7).
           MOVE 0 TO T-K2 (2) T-K2 (5).
           MOVE -1 TO T-K2 (3) T-K2 (6).
           SEARCH ALL T-ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN T-K1 (IX) = "A" AND T-K2 (IX) = 1
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH.
           SEARCH ALL T-ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN T-K1 (IX) = "A" AND T-K2 (IX) = -1
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH.
           SEARCH ALL T-ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN T-K1 (IX) = "B" AND T-K2 (IX) = -1
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH.
           SEARCH ALL T-ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN T-K1 (IX) = "C" AND T-K2 (IX) = 1
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "FOUND " N-E
           END-SEARCH.
           SEARCH ALL T-ENT
               AT END
                   DISPLAY "NOT FOUND"
               WHEN T-K1 (IX) = "C" AND T-K2 (IX) = 0
                   DISPLAY "FOUND"
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM OCCKEY.
      *>--- test
      *> id: pb5993-nested-variable-table-cites-1985-85
      *> rules: [1985-SR-VI.5.8.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5993. A refusal at 85. §1985:VI.5.8.3 SR1b (cite.py:
      *> OK): the OCCURS clause "must not be specified in a data
      *> description entry that ... Has a variable occurrence data item
      *> subordinate to it". G has OCCURS and T, a variable occurrence
      *> data item, is subordinate to it, so G is refused (COBOL0854)
      *> and the refusal cites the clause of the edition the program is
      *> compiled at, never §2023:13.18.38.3. A compiler that accepts
      *> the table, or a refusal citing another edition's clause, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5993V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01 R.
          05 G OCCURS 3 TIMES.
             10 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       P-1.
           STOP RUN.
      *>--- test
      *> id: w85_1985-SR-VI_5_8_3-legal
      *> rules: [1985-SR-VI.5.8.3-1, 1985-SR-VI.5.8.3-4, 1985-SR-VI.5.8.3-6, 1985-SR-VI.5.8.3-12]
      *> accept: [85]
      *>---
      *> Rows 1985-SR-VI.5.8.3-1, -4, -6 and -12 (THE OCCURS
      *>   CLAUSE): one program of the legal forms.
      *>   §1985:VI.5.8.3 SR1: "The OCCURS clause must not be
      *>   specified in a data description entry that: a. Has
      *>   a level-number of 01, 66, 77, or 88" (TB is level
      *>   05). §1985:VI.5.8.3 SR4: "Data-name-2 must be
      *>   specified without the subscripting normally
      *>   required." (KEY IS TK names the key with no
      *>   subscript). §1985:VI.5.8.3 SR6: "Data-name-1 must
      *>   describe an integer." (CT, the DEPENDING ON item,
      *>   is PIC 9, an integer). §1985:VI.5.8.3 SR12: "There
      *>   must not be any entry that contains an OCCURS
      *>   clause between the descriptions of the data items
      *>   identified by the data-names in the KEY IS phrase
      *>   and the subject of the entry." (TK is described
      *>   directly within TB, with no OCCURS entry between
      *>   them).
      *> Derivation. The keys 1 2 3 are ascending, so SEARCH
      *>   ALL finds key 2 and shows its value, B (the search
      *>   covers the CT = 3 current occurrences). CT is shown
      *>   through a one-digit item: 3. When CT is 1 only
      *>   occurrence 1 exists, key 1, so the WHEN condition
      *>   cannot be satisfied for any setting of the index
      *>   within the permitted range and the AT END phrase is
      *>   executed (§1985:VI.6.22.4 GR4: "control is passed
      *>   to imperative-statement-1 of the AT END phrase,
      *>   when specified").
      *> How it can fail: a compiler that rejects a form, or
      *>   searches beyond the current number of occurrences.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85OCCUR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  CT PIC 9 VALUE 3.
           05  TB OCCURS 1 TO 4 TIMES DEPENDING ON CT
                   ASCENDING KEY IS TK INDEXED BY TX.
               10  TK PIC 9.
               10  TV PIC X.
       01  E-CT PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 3 TO CT.
           MOVE "1A" TO TB (1).
           MOVE "2B" TO TB (2).
           MOVE "3C" TO TB (3).
           SET TX TO 1.
           SEARCH ALL TB
               AT END DISPLAY "NOT FOUND"
               WHEN TK (TX) = 2 DISPLAY "FOUND " TV (TX)
           END-SEARCH.
           MOVE CT TO E-CT.
           DISPLAY "COUNT " E-CT.
           MOVE 1 TO CT.
           SEARCH ALL TB
               AT END DISPLAY "NOT FOUND"
               WHEN TK (TX) = 2 DISPLAY "FOUND " TV (TX)
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM W85OCCUR.
      *>--- test
      *> id: g85_f08_01
      *> rules: [1985-SR-VI.5.8.3-10]
      *> accept: [85]
      *>---
      *> §1985:VI.5.8.3 SR10 - "A data description entry that contains
      *> format 2 of the OCCURS clause may only be followed, within that
      *> record description, by data description entries which are
      *> subordinate to it."  TBL (OCCURS 1 TO 5 DEPENDING ON CNT) is
      *> followed in REC by T-A, T-GRP, T-B and T-C, all subordinate to
      *> it, three levels deep, and REC ends there: the next entry (NXT)
      *> is a new record.  The form is granted, so the program must
      *> translate and run at 85.
      *> Expected (derived): each following entry is part of EACH
      *> occurrence of TBL, so an occurrence is T-A + T-B + T-C = 3
      *> characters; REC as a sending item with CNT outside the group
      *> uses CNT occurrences (§1985:VI.5.8.4 GR3a):
      *>   CNT=3: "H:" + "A1a" + "B2b" + "C3c" = "H:A1aB2bC3c", padded
      *>     to 20;
      *>   T-GRP (2) = "2b";  NXT = "NEXT" (a separate record);
      *>   CNT=2: "H:A1aB2b", padded to 20.
      *> A leg fails if the entries after TBL are refused, are laid out
      *> outside the occurrence (wrong REC image or T-GRP (2)), or if
      *> NXT is taken as part of REC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0801.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT                PIC 99 VALUE 3.
       01  REC.
           05  HDR            PIC X(2) VALUE "H:".
           05  TBL            OCCURS 1 TO 5 TIMES DEPENDING ON CNT.
               10  T-A        PIC X.
               10  T-GRP.
                   15  T-B    PIC 9.
                   15  T-C    PIC X.
       01  NXT                PIC X(4) VALUE "NEXT".
       01  OUT-X              PIC X(20).
       PROCEDURE DIVISION.
       P1.
           MOVE "A" TO T-A (1).
           MOVE 1 TO T-B (1).
           MOVE "a" TO T-C (1).
           MOVE "B" TO T-A (2).
           MOVE 2 TO T-B (2).
           MOVE "b" TO T-C (2).
           MOVE "C" TO T-A (3).
           MOVE 3 TO T-B (3).
           MOVE "c" TO T-C (3).
           MOVE REC TO OUT-X.
           DISPLAY "REC=[" OUT-X "]".
           DISPLAY "T-GRP2=[" T-GRP (2) "]".
           DISPLAY "NXT=[" NXT "]".
           MOVE 2 TO CNT.
           MOVE REC TO OUT-X.
           DISPLAY "REC2=[" OUT-X "]".
           EXIT PROGRAM.
       END PROGRAM G85F0801.
      *>--- test
      *> id: 1985-SR-VI_5_8_3-12
      *> rules: [1985-SR-VI.5.8.3-12]
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR12 (THE OCCURS CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2787 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. OCCKEY.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  T.
000600     05  E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
000700         10  K2 PIC 9.
000800         10  G OCCURS 2 TIMES.
000900             15  K PIC 9.
001000 PROCEDURE DIVISION.
001100 P1.
001200     DISPLAY "X".
001300     STOP RUN.
      *>--- test
      *> id: pb5192-occurs-between-two-keys-1985
      *> rules: [1985-SR-VI.5.8.3-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5192 - §1985:VI.5.8.3 SR12 (cite.py --check OK): "There must not
      *> be any entry that contains an OCCURS clause between the descriptions of
      *> the data items identified by the data-names in the KEY IS phrase and
      *> the subject of the entry." S is written between the two keys KA and KB, so it is between KB and the subject.
      *> From 2002 the entry may carry the clause unless it is a group in the
      *> key's hierarchy (§2002:F.2, item 84; pb5192_occurs_between_key_and_subject_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192KK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES ASCENDING KEY IS KA KB INDEXED BY I.
               10  KA PIC 9.
               10  S PIC X OCCURS 2 TIMES.
               10  KB PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5192-occurs-group-between-subject-and-key-1985
      *> rules: [1985-SR-VI.5.8.3-12]
      *> portable: unverified
      *>---
      *> kb/Work PB5192 - §1985:VI.5.8.3 SR12 (cite.py --check OK): "There must not
      *> be any entry that contains an OCCURS clause between the descriptions of
      *> the data items identified by the data-names in the KEY IS phrase and
      *> the subject of the entry." GS, a group table, is written between the subject E and the key K without containing it.
      *> From 2002 the entry may carry the clause unless it is a group in the
      *> key's hierarchy (§2002:F.2, item 84; pb5192_occurs_between_key_and_subject_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192GR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
               10  GS OCCURS 2 TIMES.
                   15  X3 PIC X.
               10  K PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
      *>--- test
      *> id: pb5192-occurs-between-subject-and-key-1985
      *> rules: [1985-SR-VI.5.8.3-12, SR-13.18.38.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5192 - §1985:VI.5.8.3 SR12 (cite.py --check OK): "There must not
      *> be any entry that contains an OCCURS clause between the descriptions of
      *> the data items identified by the data-names in the KEY IS phrase and
      *> the subject of the entry." S, an elementary table, is written between the subject E and the key K.
      *> From 2002 the entry may carry the clause unless it is a group in the
      *> key's hierarchy (§2002:F.2, item 84; pb5192_occurs_between_key_and_subject_2002).
      *> Fails if: the program compiles at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5192EL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 3 TIMES ASCENDING KEY IS K INDEXED BY I.
               10  S PIC X OCCURS 2 TIMES.
               10  K PIC 9.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
