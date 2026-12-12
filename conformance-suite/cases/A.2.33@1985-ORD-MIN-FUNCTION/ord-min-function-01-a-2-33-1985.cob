      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_33_3-1
      *> rules: [1989-AR-A.2.33.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.33.3 AR1 (THE ORD-MIN FUNCTION). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-RES PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-RES = FUNCTION ORD-MIN (3 "A").
           DISPLAY W-RES.
           STOP RUN.
      *>--- test
      *> id: g85_f33_05
      *> rules: [1989-AR-A.2.33.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.33.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.33.3 AR1 - more than one argument-1 of one class, with
      *> alphabetic and alphanumeric arguments mixed (lines 1, 2) and
      *> all-numeric arguments (line 3), each accepted and giving the
      *> position of the least (RV1). A refusal of the mix fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3305.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A3 PIC A(3) VALUE "CAT".
       01 W-X5 PIC X(5) VALUE "DOG".
       01 W-X4 PIC X(4) VALUE "ABC".
       01 W-A2 PIC A(2) VALUE "ZZ".
       01 W-I1 PIC 9(2) VALUE 17.
       01 W-I2 PIC 9(2) VALUE 42.
       01 W-N1 PIC 9V9 VALUE 4.5.
       01 W-O PIC 9.
       01  W-O-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-O = FUNCTION ORD-MIN (W-X5 W-A2 W-A3).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           COMPUTE W-O = FUNCTION ORD-MIN (W-A3 W-X5).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           COMPUTE W-O = FUNCTION ORD-MIN (W-I2 W-N1 W-I1).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           EXIT PROGRAM.
       END PROGRAM G85F3305.
      *>--- test
      *> id: g85_bf42_02
      *> rules: [1989-FMT-A.2.33.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.33.2 - FUNCTION ORD-MIN ( { argument-1 } ... ): the
      *> repeated argument-1 in each permitted spelling. Expected values
      *> follow from §1989:A.2.33.4 RV1 (position of the least) and RV3
      *> (leftmost on a tie); argument forms from §1989:A.2.2.
      *>   ORD-MIN (3 9 1)          -> 1 is 3rd           -> 003
      *>   ORD-MIN (4)              -> one argument       -> 001
      *>   ORD-MIN (2, 7, 2)        -> tie, leftmost      -> 001
      *>   ORD-MIN (A B 2.5 A + 1)  -> 5 -7 2.5 6         -> 002
      *>   ORD-MIN (E (ALL))        -> 10 -20 30 -20      -> 002
      *>   ORD-MIN (X "AB")         -> "AB  " = "AB" tie -> 001
      *> A leg fails if a count of arguments, a separator, an argument form
      *> or the ALL expansion is refused or mis-positioned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                    PIC 9(3)  VALUE 5.
       01  WS-B                    PIC S9(3) VALUE -7.
       01  WS-X                    PIC X(4)  VALUE "AB".
       01  WS-TAB.
           05  WS-E                PIC S9(3) OCCURS 4 TIMES.
       01  WS-N                    PIC 9(3).
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 10 TO WS-E (1).
           MOVE -20 TO WS-E (2).
           MOVE 30 TO WS-E (3).
           MOVE -20 TO WS-E (4).
           COMPUTE WS-N = FUNCTION ORD-MIN (3 9 1).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MIN (4).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MIN (2, 7, 2).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MIN (WS-A WS-B 2.5 WS-A + 1).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MIN (WS-E (ALL)).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MIN (WS-X "AB").
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM G85BF4202.
      *>--- test
      *> id: 1989-GR-A_2_33_1-p1
      *> rules: [1989-GR-A.2.33.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.33.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.33.1 p1 (THE ORD-MIN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21OMIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION ORD-MIN(3 1 9 1).
           IF NOT (R = 2)
               DISPLAY "BAD OMN1" MOVE 1 TO E.
           COMPUTE R = FUNCTION ORD-MIN("B" "C" "A").
           IF NOT (R = 3)
               DISPLAY "BAD OMN2" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION ORD-MIN(3 9 1) 5).
           IF NOT (W = 3)
               DISPLAY "BAD OMN3" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21OMIN OK" ELSE DISPLAY "S21OMIN FAIL".
           EXIT PROGRAM.
       END PROGRAM S21OMIN.
      *>--- test
      *> id: g85_f37_06
      *> rules: [1989-RV-A.2.33.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.33.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.33.4 RV1 - ORD-MIN returns the position of the
      *> argument with the least value, compared as simple conditions do
      *> (§1985:VI.6.3.1.1.1 numeric by algebraic value;
      *> §1985:VI.6.3.1.1.2 nonnumeric by the collating sequence). (3 9
      *> 2 7) -> 3; (N2=-1.25 N1=7 0.125) -> 1, where a magnitude
      *> comparison gives 3; (M5=-5 M2=-2 M9=-9) -> 3, where a magnitude
      *> comparison gives 2; ("APPLE" "PEAR" "FIG") -> 1; one argument
      *> -> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3706.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1      PIC 9(3)    VALUE 7.
       01 N2      PIC S9V99   VALUE -1.25.
       01 M2      PIC S9      VALUE -2.
       01 M5      PIC S9      VALUE -5.
       01 M9      PIC S9      VALUE -9.
       01 K       PIC 99.
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE K = FUNCTION ORD-MIN (3 9 2 7).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MIN (N2 N1 0.125).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MIN (M5 M2 M9).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MIN ("APPLE" "PEAR" "FIG").
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MIN (5).
           MOVE K TO K-E
           DISPLAY K-E.
           EXIT PROGRAM.
       END PROGRAM G85F3706.
      *>--- test
      *> id: g85_bf40_06
      *> rules: [1989-RV-A.2.33.4-2, 1989-RV-A.2.33.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MIN) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MIN compares
      *> "according to the rules for simple conditions" (§1989:A.2.33.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.33.4 RV2 - ORD-MIN compares by the rules for simple
      *> conditions; §1989:A.2.33.4 RV3 - of equal least values the
      *> position of the leftmost is returned. §1985:VI.6.3.1.1.1 -
      *> numeric operands compare by algebraic value; the length of a
      *> literal is not significant. §1985:VI.6.3.1.1.2 - a shorter
      *> nonnumeric operand is extended on the right by spaces. OMIN1
      *> -20 is least (3rd) only by algebraic value; OMIN2 "AZZZ" is
      *> least (2nd) by collating order, not length; OMIN3 2 appears 2nd
      *> and 4th, leftmost is 2; OMIN4 "AB " equals the space-extended
      *> "AB" so the leftmost (1) is returned, and a length compare
      *> gives 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4006.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NEG20 PIC S9(2) VALUE -20.
       01 N1 PIC S9(3) VALUE -5.
       01 N2 PIC S9(3)V9 VALUE +3.5.
       01 N3 PIC 9(1) VALUE 2.
       01 R PIC -9(3).9(3).
       01 I PIC 9.
       01 A1 PIC X(4) VALUE "AZZZ".
       01 A2 PIC X(1) VALUE "B".
       01  I-E PIC X.
       PROCEDURE DIVISION.
       P1.
           COMPUTE I = FUNCTION ORD-MIN (9 10.5 NEG20).
           MOVE I TO I-E
           DISPLAY "OMIN1 " I-E.
           COMPUTE I = FUNCTION ORD-MIN (A2 A1 A2).
           MOVE I TO I-E
           DISPLAY "OMIN2 " I-E.
           COMPUTE I = FUNCTION ORD-MIN (5 2 7 2).
           MOVE I TO I-E
           DISPLAY "OMIN3 " I-E.
           COMPUTE I = FUNCTION ORD-MIN ("AB " "AB" "B").
           MOVE I TO I-E
           DISPLAY "OMIN4 " I-E.
           EXIT PROGRAM.
       END PROGRAM G85BF4006.
