      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_2-p1
      *> rules: [1989-AR-A.2.2-p1, 1989-GR-A.1.2.1-p1, 1989-GR-A.1.2.3-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 p1; §1989:A.1.2.1 p1; §1989:A.1.2.3 p1 (THE
      *> EVOLUTION OF CODASYL COBOL). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from written and
      *> run by the PB5453 reader of lineage-reads-1985/s-19.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-19 p18: functions and their arguments at 85 (1989 A.1.2.1
      * p1, A.1.2.3 p1, A.2.2 p1). Zero arguments (CURRENT-DATE),
      * one, a variable number (MAX of 1, 3, 5 arguments); arguments
      * as identifiers, arithmetic expressions and literals; order
      * decides meaning (MOD 11 3 vs MOD 3 11); the value is fixed
      * when the function is referenced (the loop's MOD changes).
      * Each line prints OK or BAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A   PIC 99 VALUE 11.
       01  B   PIC 99 VALUE 3.
       01  I   PIC 9.
       01  R   PIC S9(4).
       01  D   PIC X(8).
       01  ACC PIC X(5) VALUE SPACES.
       01  DG  PIC 9.
       01  R-E PIC +9999.
       PROCEDURE DIVISION.
       M.
           MOVE FUNCTION CURRENT-DATE TO D.
           IF D IS NUMERIC DISPLAY "OK  ZERO ARGS"
           ELSE DISPLAY "BAD ZERO ARGS " D.
           COMPUTE R = FUNCTION MAX (7).
           IF R = 7 DISPLAY "OK  ONE ARG" ELSE
           MOVE R TO R-E
           DISPLAY "BAD ONE " R-E.
           COMPUTE R = FUNCTION MAX (A, 4, B + 20).
           IF R = 23 DISPLAY "OK  THREE ARGS EXPR"
           ELSE
           MOVE R TO R-E
           DISPLAY "BAD THREE " R-E.
           COMPUTE R = FUNCTION MIN (9 8 A B 5).
           IF R = 3 DISPLAY "OK  FIVE ARGS" ELSE
           MOVE R TO R-E
           DISPLAY "BAD FIVE " R-E.
           COMPUTE R = FUNCTION MOD (A, B).
           IF R = 2 DISPLAY "OK  MOD A B" ELSE
           MOVE R TO R-E
           DISPLAY "BAD MOD A B " R-E.
           COMPUTE R = FUNCTION MOD (B, A).
           IF R = 3 DISPLAY "OK  MOD B A" ELSE
           MOVE R TO R-E
           DISPLAY "BAD MOD B A " R-E.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               COMPUTE R = FUNCTION MOD (I, 3)
               MOVE R TO DG
               MOVE DG TO ACC (I:1)
           END-PERFORM.
           IF ACC = "12012" DISPLAY "OK  AT REFERENCE"
           ELSE DISPLAY "BAD AT REFERENCE " ACC.
           EXIT PROGRAM.
       END PROGRAM S19P18.
      *>--- test
      *> id: pb5924-fn-arg-class-85
      *> rules: [1989-AR-A.2.2-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1989:A.2.2 (cite.py: OK): "Arguments may be required to have a certain class or a subset of a certain class"
      *> UPPER-CASE requires an alphabetic or alphanumeric argument; a numeric data item is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 X PIC 9V9 VALUE 6.5.
       01 W PIC X(3) VALUE "abc".
       01 R PIC 9.
       01 A PIC X(3).
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION UPPER-CASE(N) TO A.
           STOP RUN.
      *>--- test
      *> id: pb5924-fn-arg-class-ok-85
      *> rules: [1989-AR-A.2.2-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1989:A.2.2 (cite.py: OK): "Arguments may be required to have a certain class or a subset of a certain class"
      *> Arguments of the required class (alphanumeric, integer, numeric expression) are accepted and run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 X PIC 9V9 VALUE 6.5.
       01 W PIC X(3) VALUE "abc".
       01 R PIC 9.
       01 A PIC X(3).
       01  R-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION UPPER-CASE(W) TO A.
           DISPLAY A.
           COMPUTE R = FUNCTION MOD(7 3).
           MOVE R TO R-E
           DISPLAY R-E.
           COMPUTE R = FUNCTION SQRT(N + 4).
           MOVE R TO R-E
           DISPLAY R-E.
           EXIT PROGRAM.
       END PROGRAM FNPRB.
      *>--- test
      *> id: pb5924-fn-arg-class-subset-85
      *> rules: [1989-AR-A.2.2-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1989:A.2.2 (cite.py: OK): "Arguments may be required to have a certain class or a subset of a certain class"
      *> CHAR requires an integer argument (a subset of class numeric); PIC 9V9 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 X PIC 9V9 VALUE 6.5.
       01 W PIC X(3) VALUE "abc".
       01 R PIC 9.
       01 A PIC X(3).
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION CHAR(X) TO A.
           STOP RUN.
      *>--- test
      *> id: 1989-AR-A_2_2-p3
      *> rules: [1989-AR-A.2.2-p3]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 p3 (THE EVOLUTION OF CODASYL COBOL). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-FLAG PIC 9 VALUE 0.
       01  W-R    PIC S9(4)V9(4) VALUE 0.
       PROCEDURE DIVISION.
       P0.
           IF W-FLAG = 1
               COMPUTE W-R = FUNCTION LOG (0)
               COMPUTE W-R = FUNCTION SQRT (-4)
               COMPUTE W-R = FUNCTION MOD (7, 0)
           END-IF.
           DISPLAY "R01 OK".
           EXIT PROGRAM.
       END PROGRAM R01.
      *>--- test
      *> id: 1989-AR-A_2_2-p4
      *> rules: [1989-AR-A.2.2-p4, 1989-AR-A.2.2-p5]
      *> accept: [85]
      *>---
      *> §1989:A.2.2 p4; §1989:A.2.2 p5 (THE EVOLUTION OF CODASYL
      *> COBOL). An output test: the program must translate and run at
      *> 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/s-19.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-19 p20: ALL subscripts (1989 A.2.2 p4, p5). A table named
      * with qualifiers and ALL; two ALL subscripts expand rightmost
      * first (ORD-MAX finds 6 at expanded position 4, row 2 col 1;
      * ORD-MIN finds 0 at position 3); ALL beside a literal
      * subscript; an ALL whose table has OCCURS DEPENDING ON uses
      * the object's current value. Each line prints OK or BAD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P20.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T  PIC 9 OCCURS 4 TIMES.
       01  G2.
           05  T  PIC 9 OCCURS 4 TIMES.
       01  M.
           05  ROW OCCURS 2 TIMES.
               10  C PIC 9 OCCURS 3 TIMES.
       01  N   PIC 9 VALUE 3.
       01  V.
           05  E  PIC 9 OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  R   PIC S9(4).
       01  R-E PIC +9999.
       PROCEDURE DIVISION.
       P.
           MOVE "1928" TO G1.
           MOVE "5555" TO G2.
           MOVE "130612" TO M.
           MOVE 5 TO N.
           MOVE "12399" TO V.
           MOVE 3 TO N.
           COMPUTE R = FUNCTION MAX (T OF G1 (ALL)).
           IF R = 9 DISPLAY "OK  QUALIFIED ALL" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION SUM (T IN G1 (ALL)).
           IF R = 20 DISPLAY "OK  SUM ALL" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION ORD-MAX (C (ALL, ALL)).
           IF R = 4 DISPLAY "OK  ORDER MAX" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION ORD-MIN (C (ALL, ALL)).
           IF R = 3 DISPLAY "OK  ORDER MIN" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION SUM (C (ALL, 2)).
           IF R = 4 DISPLAY "OK  ALL ROW COL 2" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION SUM (C (2, ALL)).
           IF R = 9 DISPLAY "OK  ROW 2 ALL" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION SUM (E (ALL)).
           IF R = 6 DISPLAY "OK  ODO RANGE" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           MOVE 5 TO N.
           COMPUTE R = FUNCTION SUM (E (ALL)).
           IF R = 24 DISPLAY "OK  ODO RANGE 5" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           COMPUTE R = FUNCTION MAX (T OF G1 (ALL), T OF G2 (2), 0).
           IF R = 9 DISPLAY "OK  ALL AMONG ARGS" ELSE
           MOVE R TO R-E
           DISPLAY "BAD " R-E.
           EXIT PROGRAM.
       END PROGRAM S19P20.
      *>--- test
      *> id: pb5924-fn-not-receiving-85
      *> rules: [1989-GR-A.2.3-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1989:A.2.3 (cite.py: OK): "Data item functions are treated as elementary data items and can not be receiving operands"
      *> A function-identifier as the receiving operand of ADD is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 X PIC 9V9 VALUE 6.5.
       01 W PIC X(3) VALUE "abc".
       01 R PIC 9.
       01 A PIC X(3).
       PROCEDURE DIVISION.
       P0.
           ADD 1 TO FUNCTION INTEGER(N).
           STOP RUN.
      *>--- test
      *> id: pb5924-fn-sending-elementary-85
      *> rules: [1989-GR-A.2.3-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1989:A.2.3 (cite.py: OK): "Data item functions are treated as elementary data items and can not be receiving operands"
      *> An alphanumeric function is an elementary sending item: moved, reference-modified, moved to a
      *> group (space-filled as an alphanumeric move) and displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNSEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3) VALUE "abc".
       01 A PIC X(3).
       01 G.
          05 G1 PIC X(2).
          05 G2 PIC X(2).
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION UPPER-CASE(W) TO A.
           DISPLAY A.
           MOVE FUNCTION UPPER-CASE(W)(2:2) TO A.
           DISPLAY A "|".
           MOVE FUNCTION UPPER-CASE(W) TO G.
           DISPLAY G "|".
           DISPLAY FUNCTION UPPER-CASE(W).
           EXIT PROGRAM.
       END PROGRAM FNSEND.
      *>--- test
      *> id: 1989-GR-A_2_4-p1
      *> rules: [1989-GR-A.2.4-p1, 1989-GR-A.2.4-p2, 1989-GR-A.2.4-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION CHAR/MIN/ORD) and fixes none:
      *> without a PROGRAM COLLATING SEQUENCE clause "the program
      *> collating sequence is the native collating sequence"
      *> (§1985:VI.4.4.4 GR6), which the implementor defines, so the
      *> value read (and the order, where the function compares) is the
      *> implementor's and no portable program observes it. FUNCTION
      *> ORD returns "the ordinal position of argument-1 in the
      *> collating sequence for the program" (§1989:A.2.31.4 RV1).
      *> FUNCTION CHAR: "If the current program collating sequence was
      *> not specified by an ALPHABET clause, the implementor
      *> determines the value" (§1989:A.2.9.4 RV2). FUNCTION MIN
      *> compares "according to the rules for simple conditions"
      *> (§1989:A.2.27.4 RV1). No portable program observes the
      *> expected lines, so the test stays out of the portable suite
      *> and WiseOwl alone runs it.
      *> §1989:A.2.4 p1; §1989:A.2.4 p2; §1989:A.2.4 p3 (THE EVOLUTION
      *> OF CODASYL COBOL). An output test: the program must translate
      *> and run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *  g3-fn-table: §1989:A.2.4 p1-p3. Every function Table 1 lists
      *  is available at 85, each called with arguments of the type
      *  its Arguments column gives (A alphabetic, I integer,
      *  N numeric, X alphanumeric). Each check that holds adds 1 to
      *  WS-OK; the program DISPLAYs FN-TABLE OK when all 42 hold.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G3FNTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OK   PIC 99 VALUE 0.
       01  WS-A    PIC A(3) VALUE "abc".
       01  WS-X    PIC X(3) VALUE "aBc".
       01  WS-I    PIC 9(4) VALUE 3.
       01  WS-N    PIC 9V9  VALUE 0.5.
       01  WS-R    PIC S9(8)V9(6).
       01  WS-S    PIC X(21).
       01  WS-OK-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE WS-R = FUNCTION ACOS(1).
           IF WS-R = 0 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ANNUITY(0, 4).
           IF WS-R = 0.25 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ASIN(0).
           IF WS-R = 0 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION ATAN(0).
           IF WS-R = 0 ADD 1 TO WS-OK.
           IF FUNCTION CHAR(66) = "A" ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION COS(0).
           IF WS-R = 1 ADD 1 TO WS-OK.
           MOVE FUNCTION CURRENT-DATE TO WS-S.
           IF WS-S(1:8) IS NUMERIC ADD 1 TO WS-OK.
           IF FUNCTION DATE-OF-INTEGER(1) = 16010101 ADD 1 TO WS-OK.
           IF FUNCTION DAY-OF-INTEGER(1) = 1601001 ADD 1 TO WS-OK.
           IF FUNCTION FACTORIAL(WS-I) = 6 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER(-1.5) = -2 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-OF-DATE(16010102) = 2 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-OF-DAY(1601002) = 2 ADD 1 TO WS-OK.
           IF FUNCTION INTEGER-PART(-1.5) = -1 ADD 1 TO WS-OK.
           IF FUNCTION LENGTH(WS-A) = 3 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION LOG(1).
           IF WS-R = 0 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION LOG10(100).
           IF WS-R = 2 ADD 1 TO WS-OK.
           IF FUNCTION LOWER-CASE(WS-X) = "abc" ADD 1 TO WS-OK.
           IF FUNCTION MAX(1, WS-I, 2) = 3 ADD 1 TO WS-OK.
           IF FUNCTION MEAN(1, 2, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION MEDIAN(1, 9, 3) = 3 ADD 1 TO WS-OK.
           IF FUNCTION MIDRANGE(1, 9, 3) = 5 ADD 1 TO WS-OK.
           IF FUNCTION MIN(WS-A, "abd") = "abc" ADD 1 TO WS-OK.
           IF FUNCTION MOD(-7, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION NUMVAL(" 12.5 ") = 12.5 ADD 1 TO WS-OK.
           IF FUNCTION NUMVAL-C("$1,234", "$") = 1234 ADD 1 TO WS-OK.
           IF FUNCTION ORD("A") = 66 ADD 1 TO WS-OK.
           IF FUNCTION ORD-MAX(1, 9, 3) = 2 ADD 1 TO WS-OK.
           IF FUNCTION ORD-MIN(4, 9, 3) = 3 ADD 1 TO WS-OK.
           IF FUNCTION PRESENT-VALUE(0, 1, 2) = 3 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION RANDOM(1).
           IF WS-R >= 0 AND WS-R < 1 ADD 1 TO WS-OK.
           IF FUNCTION RANGE(1, 9, 3) = 8 ADD 1 TO WS-OK.
           IF FUNCTION REM(-7, 3) = -1 ADD 1 TO WS-OK.
           IF FUNCTION REVERSE(WS-X) = "cBa" ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION SIN(0).
           IF WS-R = 0 ADD 1 TO WS-OK.
           IF FUNCTION SQRT(4) = 2 ADD 1 TO WS-OK.
           IF FUNCTION STANDARD-DEVIATION(2, 2) = 0 ADD 1 TO WS-OK.
           IF FUNCTION SUM(1, WS-N, 2) = 3.5 ADD 1 TO WS-OK.
           COMPUTE WS-R = FUNCTION TAN(0).
           IF WS-R = 0 ADD 1 TO WS-OK.
           IF FUNCTION UPPER-CASE(WS-A) = "ABC" ADD 1 TO WS-OK.
           IF FUNCTION VARIANCE(1, 3) = 1 ADD 1 TO WS-OK.
           MOVE FUNCTION WHEN-COMPILED TO WS-S.
           IF WS-S(1:8) IS NUMERIC ADD 1 TO WS-OK.
           IF WS-OK = 42
               DISPLAY "FN-TABLE OK"
           ELSE
               MOVE WS-OK TO WS-OK-E
               DISPLAY "FN-TABLE FAIL " WS-OK-E
           END-IF.
           EXIT PROGRAM.
       END PROGRAM G3FNTAB.
      *>--- test
      *> id: 1989-GR-A_2_4-p5
      *> rules: [1989-GR-A.2.4-p5]
      *> accept: [85]
      *>---
      *> §1989:A.2.4 p5 (THE EVOLUTION OF CODASYL COBOL). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G4FNTYPES.
      * 1989 A.2.4 p5: Type column I integer, N numeric, X alnum.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WI   PIC S9(4)V99.
       01 WN   PIC S9(4)V99.
       01 WX   PIC X(4).
       01 OK-COUNT PIC 9 VALUE 0.
       01  WI-E PIC +9999.99.
       01  WN-E PIC +9999.99.
       PROCEDURE DIVISION.
       P0.
      * INTEGER is type I: an integer value.
           COMPUTE WI = FUNCTION INTEGER (3.7) + 0.
           IF WI = 3 ADD 1 TO OK-COUNT
               DISPLAY "I-OK"
           ELSE
           MOVE WI TO WI-E
           DISPLAY "I-BAD " WI-E.
      * SQRT is type N: a numeric value with a fraction.
           COMPUTE WN = FUNCTION SQRT (2.25).
           IF WN = 1.5 ADD 1 TO OK-COUNT
               DISPLAY "N-OK"
           ELSE
           MOVE WN TO WN-E
           DISPLAY "N-BAD " WN-E.
      * UPPER-CASE is type X: an alphanumeric value.
           MOVE FUNCTION UPPER-CASE ("abcd") TO WX.
           IF WX = "ABCD" ADD 1 TO OK-COUNT
               DISPLAY "X-OK"
           ELSE DISPLAY "X-BAD " WX.
           IF OK-COUNT = 3 DISPLAY "ALL-OK"
           ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM G4FNTYPES.
