      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c09_item_ident_func_subscript
      *> rules: [GR-14.6.4-2, GR-14.6.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.6.4 2) 4) — function evaluation and subscript
      *>            evaluation
      *> both precede reference modification in item identification.
      *> Rule (§2023:14.6.4): "The item identification steps that are
      *> applicable to that identifier are evaluated in the following
      *> order: ... 2) function evaluation ... 4) subscript evaluation
      *> ... 7) reference modification", and "If a step in the
      *> evaluation of an identifier requires evaluation of another
      *> identifier or an arithmetic expression, that evaluation is
      *> done in full before proceeding to the next step."
      *> cite.py: OK  §2023:14.6.4 GR2  (Item identification) function
      *>            evaluation
      *> cite.py: OK  §2023:14.6.4 GR4  (Item identification) subscript
      *>            evaluation
      *> cite.py: OK  §2023:14.6.4 GR7  (Item identification) reference
      *>            modification
      *> cite.py: OK  §2023:14.6.4   (Item identification) "that evaluation
      *>            is
      *>          done in full before proceeding to the next step"
      *> L1C09F (CTR) adds 1 to the EXTERNAL counter K and returns K;
      *> L1C09G (STRF) adds 1 to K and returns "wxyz". Each activation
      *> is therefore time-stamped by K.
      *> Line 1: MOVE FUNCTION L1C09G (FUNCTION L1C09F : 1) with K=0.
      *>   Step 2 (function evaluation of L1C09G) runs first: K=1,
      *>   value "wxyz". Step 7 (reference modification) then evaluates
      *>   its leftmost position: L1C09F -> K=2, returns 2. Position 2
      *>   length 1 of "wxyz" = "x". -> "F X=x K=2". (A modifier
      *>   evaluated first would give start 1 -> "w".)
      *> Line 2: MOVE E (FUNCTION L1C09F) (FUNCTION L1C09F : 1), K=0,
      *>   E = "abcd" "efgh" "ijkl". Step 4 (subscript) first: K=1,
      *>   E(1)="abcd"; step 7 then: K=2, start 2 -> "b".
      *>   -> "S X=b K=2". (Modifier first: start 1, E(2) -> "e".)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1C09F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO K.
           MOVE K TO R.
           GOBACK.
       END FUNCTION L1C09F.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1C09G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 EXTERNAL.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO K.
           MOVE "wxyz" TO R.
           GOBACK.
       END FUNCTION L1C09G.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION L1C09F
           FUNCTION L1C09G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 EXTERNAL.
       01 X PIC X.
       01 TBL.
          05 E PIC X(4) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO K.
           MOVE FUNCTION L1C09G (FUNCTION L1C09F : 1) TO X.
           DISPLAY "F X=" X " K=" K.
           MOVE "abcd" TO E (1).
           MOVE "efgh" TO E (2).
           MOVE "ijkl" TO E (3).
           MOVE 0 TO K.
           MOVE E (FUNCTION L1C09F) (FUNCTION L1C09F : 1) TO X.
           DISPLAY "S X=" X " K=" K.
           GOBACK.
       END PROGRAM L1C09H.
      *>--- test
      *> id: pb5119_odo_object_changed_by_statement
      *> rules: [GR-14.6.4-6, GR-14.9.25.4-1, GR-14.9.43.4-8, GR-14.9.48.4-11, GR-14.9.37.4-4]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5119 review R1-1, the sibling sweep - a statement that stores into the OCCURS DEPENDING ON object of
      *> one of its own operands.  Every answer below is the same at every edition.
      *>
      *> §2023:14.6.4 (checked with scripts/spec/cite.py --check): item identification, step 6 "length evaluation for an
      *> occurs-depending group item", is done "as the first operation of the execution of that statement" unless
      *> otherwise specified; §2023:13.18.38.4 GR8 a (checked) uses data-name-1's value "at the start of the operation",
      *> as §1985:VI.5.8.4 GR3 a (checked) does at COBOL-85.
      *>
      *> L1 STRING "XYZ" INTO G WITH POINTER N, N = 1: G is identified at length 1 (§2023:14.9.43.4 GR8, checked: a
      *>    pointer that "exceeds the number of character positions in the data item referenced by identifier-3" stops
      *>    the transfer).  "X" moves to position 1, N becomes 2, 2 exceeds 1: overflow.  N 2, record HX.....
      *> L2 UNSTRING G DELIMITED "," INTO N W, N = 6, G = "2,XYZW": G is examined at the length it was identified with
      *>    (§2023:14.9.48.4 GR11, checked), so storing 2 into N does not shorten it: N 2, W XYZW.
      *> L3 MOVE G TO N W, N = 6, G = "2ABCDE": "The length of the data item referenced by identifier-1 is evaluated only
      *>    once, immediately before the data is moved to the first of the receiving operands" (§2023:14.9.25.4 GR1,
      *>    checked; §1985:VI.6.19.4 GR2, checked, says the same): N 2, W 2ABCDE.
      *> L4 MOVE S TO N G, S = "000003": "Item identification for identifier-2 is performed immediately before the data is
      *>    moved to the respective data item" (§2023:14.9.25.4 GR1; §1985:VI.6.19.4 GR2: "Any length evaluation ... associated
      *>    with identifier-2 is evaluated immediately before the data is moved to the respective data item"), so G receives
      *>    at N = 3: "000" and the rest unchanged: H000...
      *> L5 SEARCH TE VARYING N, N = 2, the search index at 1: N is incremented with the index (§2023:14.9.37.4 GR3 b 2,
      *>    checked), and each new index setting is tested against "the permissible range of occurrence values"
      *>    (§2023:14.9.37.4 GR4; §1985:VI.6.22.4 GR2 b, both checked), the current value of data-name-1
      *>    (§2023:13.18.38.4 GR7, checked).  TE is a table element, not an occurs-depending group, so step 6 of 14.6.4
      *>    does not fix it.  Index 5 is within N = 6 when "E" is tested: FOUND N 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119SIBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  W   PIC X(6).
       01  S   PIC X(6).
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  T.
           05  TE PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N
                  INDEXED BY IX.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE 1 TO N.
           STRING "XYZ" DELIMITED SIZE INTO G WITH POINTER N
               ON OVERFLOW DISPLAY "L1 OVERFLOW"
           END-STRING.
           MOVE N TO N-E
           DISPLAY "L1 " N-E.
           MOVE 6 TO N. DISPLAY "L1 " R.
           MOVE "H2,XYZW" TO R. MOVE SPACES TO W.
           UNSTRING G DELIMITED "," INTO N W.
           MOVE N TO N-E
           DISPLAY "L2 " N-E " " W.
           MOVE 6 TO N. MOVE "H2ABCDE" TO R.
           MOVE G TO N W.
           MOVE N TO N-E
           DISPLAY "L3 " N-E " " W.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE "000003" TO S.
           MOVE S TO N G.
           MOVE 6 TO N. DISPLAY "L4 " R.
           MOVE "ABCDEF" TO T. MOVE 2 TO N.
           SET IX TO 1.
           SEARCH TE VARYING N
               AT END
               MOVE N TO N-E
               DISPLAY "L5 END N " N-E
               WHEN TE (IX) = "E"
               MOVE N TO N-E
               DISPLAY "L5 FOUND N " N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB5119SIBS.
      *>--- test
      *> id: pb1123_inspect_item_identification_once
      *> rules: [GR-14.6.4-7, GR-14.9.22.4-6, GR-14.9.22.4-19]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> PB1123 (INSPECT arm) - ISO 14.9.22.4 GR6: "Item identification for any identifier is done only once as the
      *>   first operation in the execution of the INSPECT statement."  (cite.py --check 14.9.22.4 -> OK 6)
      *> GR19: "Item identification of any identifier in the format 2 statement is done only once before
      *>   executing the format 1 statement."  (cite.py --check 14.9.22.4 -> OK 19)
      *> 14.6.4 7): the identifiers within a statement are evaluated in left to right order as the first
      *>   operation of the execution of that statement.  (cite.py --check 14.6.4 -> OK 7)
      *> So every subscript and reference modifier in the statement is evaluated BEFORE the statement tallies or
      *> replaces anything; a subscript that names a TALLYING counter keeps the value it had at the start.
      *> A - INSPECT YE(J) TALLYING J ... REPLACING: YE(J) is identified with J = 1, J then counts 3 more
      *>     ("AAA" holds three A) and the replaced image is written back to YE(1) - ZZZ AAA AAA AAA AAA -
      *>     not to YE(4), which re-evaluating J after the tally selected.
      *> B - a format 3 statement: T(ND) in the REPLACING phrase is identified as T(1) = "P" before ND is
      *>     incremented (GR19), so "AAB" becomes "PPB"; ND ends at 1 + 2 = 3.
      *> C - a counter subscripted by an EARLIER counter of the same statement: CNT(I) is identified with
      *>     I = 1, so the single "B" is tallied into CNT(1) while I takes the two "A": I = 3, CNT = 10000.
      *> D - a reference-modified identifier-1: R6(ND:3) is identified as R6(2:3) = "BCD" with ND = 2; the tally
      *>     adds two to ND (B and C) and the replaced image "xyD" is written back to R6(2:3), not to R6(4:3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1123INS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y.
          05 YE PIC X(3) OCCURS 5 VALUE "AAA".
       01 J PIC 9 VALUE 1.
       01 S1 PIC X(6).
       01 ND PIC 9 VALUE 1.
       01 TT.
          05 T PIC X OCCURS 3 VALUE SPACE.
       01 I PIC 9 VALUE 1.
       01 CT.
          05 CNT PIC 9 OCCURS 5 VALUE 0.
       01 R6 PIC X(6).
       01  J-E PIC X.
       01  ND-E PIC X.
       01  I-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQR" TO TT.
           INSPECT YE(J) TALLYING J FOR ALL "A" REPLACING ALL "A" BY
               "Z".
           MOVE J TO J-E
           DISPLAY "A=" J-E " " Y.
           MOVE "AAB" TO S1.
           MOVE 1 TO ND.
           INSPECT S1 TALLYING ND FOR ALL "A" REPLACING ALL "A" BY
               T(ND).
           MOVE ND TO ND-E
           DISPLAY "B=" S1 " " ND-E.
           MOVE "AAB" TO S1.
           MOVE 1 TO I.
           INSPECT S1 TALLYING I FOR ALL "A" CNT(I) FOR ALL "B".
           MOVE I TO I-E
           DISPLAY "C=" I-E " " CT.
           MOVE "ABCDEF" TO R6.
           MOVE 2 TO ND.
           INSPECT R6(ND:3) TALLYING ND FOR ALL "B" "C"
                  REPLACING ALL "B" BY "x" ALL "C" BY "y".
           MOVE ND TO ND-E
           DISPLAY "D=" R6 " " ND-E.
           EXIT PROGRAM.
       END PROGRAM PB1123INS.
