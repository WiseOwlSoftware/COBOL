      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_32_3-1
      *> rules: [1989-AR-A.2.32.3-1]
      *> portable: unverified
      *>---
      *> §1989:A.2.32.3 AR1 (THE ORD-MAX FUNCTION). A refusal: the rule
      *> forbids line 11 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORDMX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC 9 VALUE 3.
       01  N2 PIC 9 VALUE 5.
       01  A1 PIC X VALUE "A".
       01  R  PIC 99.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R = FUNCTION ORD-MAX (N1 A1).
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: g85_f33_04
      *> rules: [1989-AR-A.2.32.3-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.3 AR1 - more than one argument-1 of one class, with
      *> alphabetic and alphanumeric arguments mixed (lines 1, 2) and
      *> all-numeric arguments (line 3), each accepted and giving the
      *> position of the greatest (RV1). A refusal of the mix fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3304.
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
           COMPUTE W-O = FUNCTION ORD-MAX (W-A3 W-X5 W-A2).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           COMPUTE W-O = FUNCTION ORD-MAX (W-X5 W-A3).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           COMPUTE W-O = FUNCTION ORD-MAX (W-I1 W-N1 W-I2).
           MOVE W-O TO W-O-E
           DISPLAY W-O-E.
           EXIT PROGRAM.
       END PROGRAM G85F3304.
      *>--- test
      *> id: g85_bf42_01
      *> rules: [1989-FMT-A.2.32.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.32.2 - FUNCTION ORD-MAX ( { argument-1 } ... ): the
      *> repeated argument-1 in each permitted spelling. Expected values
      *> follow from §1989:A.2.32.4 RV1 (position of the greatest) and RV3
      *> (leftmost on a tie); argument forms from §1989:A.2.2 (identifiers,
      *> arithmetic expressions, literals; a table with an ALL subscript
      *> for a repeated argument).
      *>   ORD-MAX (3 9 1)          -> 9 is 2nd           -> 002
      *>   ORD-MAX (4)              -> one argument       -> 001
      *>   ORD-MAX (7, 7, 2)        -> tie, leftmost      -> 001
      *>   ORD-MAX (A B 2.5 A + 1)  -> 5 -7 2.5 6         -> 004
      *>   ORD-MAX (E (ALL))        -> 10 -20 30 30       -> 003
      *>   ORD-MAX (X "AB")         -> "AB  " = "AB" tie -> 001
      *> A leg fails if a count of arguments, a separator, an argument form
      *> or the ALL expansion is refused or mis-positioned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4201.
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
           MOVE 30 TO WS-E (4).
           COMPUTE WS-N = FUNCTION ORD-MAX (3 9 1).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MAX (4).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MAX (7, 7, 2).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MAX (WS-A WS-B 2.5 WS-A + 1).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MAX (WS-E (ALL)).
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           COMPUTE WS-N = FUNCTION ORD-MAX (WS-X "AB").
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E.
           EXIT PROGRAM.
       END PROGRAM G85BF4201.
      *>--- test
      *> id: 1989-GR-A_2_32_1-p1
      *> rules: [1989-GR-A.2.32.1-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.1 p1 (THE ORD-MAX FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21OMAX.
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
           COMPUTE R = FUNCTION ORD-MAX(3 9 1 9).
           IF NOT (R = 2)
               DISPLAY "BAD OMX1" MOVE 1 TO E.
           COMPUTE R = FUNCTION ORD-MAX("B" "C" "A").
           IF NOT (R = 2)
               DISPLAY "BAD OMX2" MOVE 1 TO E.
           COMPUTE W = FUNCTION MOD(FUNCTION ORD-MAX(3 9 1) 5).
           IF NOT (W = 2)
               DISPLAY "BAD OMX3" MOVE 1 TO E.
           IF E = 0 DISPLAY "S21OMAX OK" ELSE DISPLAY "S21OMAX FAIL".
           EXIT PROGRAM.
       END PROGRAM S21OMAX.
      *>--- test
      *> id: g85_f37_05
      *> rules: [1989-RV-A.2.32.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.4 RV1 - ORD-MAX returns the position of the
      *> argument with the greatest value, compared as simple conditions
      *> do (§1985:VI.6.3.1.1.1 numeric by algebraic value;
      *> §1985:VI.6.3.1.1.2 nonnumeric by the collating sequence). (3 9
      *> 2 7) -> 2; (N2=-1.25 N1=7 0.125) -> 2; (M5=-5 M2=-2 M9=-9) ->
      *> 2, where a magnitude comparison gives 3; ("APPLE" "PEAR" "FIG")
      *> -> 2 (P > F > A in any native letter order); one argument -> 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3705.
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
           COMPUTE K = FUNCTION ORD-MAX (3 9 2 7).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (N2 N1 0.125).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (M5 M2 M9).
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX ("APPLE" "PEAR" "FIG").
           MOVE K TO K-E
           DISPLAY K-E.
           COMPUTE K = FUNCTION ORD-MAX (5).
           MOVE K TO K-E
           DISPLAY K-E.
           EXIT PROGRAM.
       END PROGRAM G85F3705.
      *>--- test
      *> id: g85_bf40_05
      *> rules: [1989-RV-A.2.32.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.4 RV2 - ORD-MAX compares by the rules for simple
      *> conditions. §1985:VI.6.3.1.1.1 - numeric operands compare by
      *> algebraic value; the length of a literal is not significant.
      *> §1985:VI.6.3.1.1.2 - a shorter nonnumeric operand is extended
      *> on the right by spaces. OMAX1 10.5 is greatest (2nd), not 9 by
      *> digit count or -20 by magnitude; OMAX2 "B" outranks "AZZZ"
      *> (1st) regardless of length; OMAX3 "ABC" outranks the
      *> space-extended "AB" (2nd).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4005.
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
           COMPUTE I = FUNCTION ORD-MAX (9 10.5 NEG20).
           MOVE I TO I-E
           DISPLAY "OMAX1 " I-E.
           COMPUTE I = FUNCTION ORD-MAX (A2 A1).
           MOVE I TO I-E
           DISPLAY "OMAX2 " I-E.
           COMPUTE I = FUNCTION ORD-MAX ("AB" "ABC").
           MOVE I TO I-E
           DISPLAY "OMAX3 " I-E.
           EXIT PROGRAM.
       END PROGRAM G85BF4005.
      *>--- test
      *> id: g85_f38_06
      *> rules: [1989-RV-A.2.32.4-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD-MAX) and fixes none: without
      *> a PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD-MAX compares
      *> "according to the rules for simple conditions" (§1989:A.2.32.4
      *> RV2). No portable program observes the expected lines, so the
      *> test stays out of the portable suite and WiseOwl alone runs
      *> it.
      *> §1989:A.2.32.4 RV3 - when more than one argument-1 has the
      *> greatest value, ORD-MAX returns the position of the LEFTMOST
      *> one. Legs: a numeric tie in the middle (3 7 7 2 -> 2); a tie
      *> at both ends (9 1 9 -> 1); all equal (5 5 5 -> 1); a tie of
      *> equal values of different scale (1 7.00 7 -> 2); an
      *> alphanumeric tie ("B" "C" "A" "C" -> 2); and a tie that
      *> holds only by the space padding of a simple condition
      *> (§1989:A.2.32.4 RV2: "AB" = "AB  ", greater than "A" -> 1).
      *> Taking the rightmost tie prints 3, 3, 3, 3, 4, 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3806.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-AB2       PIC X(2) VALUE "AB".
       01  W-AB4       PIC X(4) VALUE "AB".
       01  W-A1        PIC X    VALUE "A".
       01  W-N         PIC 9.
       01  W-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-N = FUNCTION ORD-MAX (3 7 7 2).
           MOVE W-N TO W-N-E
           DISPLAY "O1 " W-N-E.
           COMPUTE W-N = FUNCTION ORD-MAX (9 1 9).
           MOVE W-N TO W-N-E
           DISPLAY "O2 " W-N-E.
           COMPUTE W-N = FUNCTION ORD-MAX (5 5 5).
           MOVE W-N TO W-N-E
           DISPLAY "O3 " W-N-E.
           COMPUTE W-N = FUNCTION ORD-MAX (1 7.00 7).
           MOVE W-N TO W-N-E
           DISPLAY "O4 " W-N-E.
           COMPUTE W-N = FUNCTION ORD-MAX ("B" "C" "A" "C").
           MOVE W-N TO W-N-E
           DISPLAY "O5 " W-N-E.
           COMPUTE W-N = FUNCTION ORD-MAX (W-AB2 W-AB4 W-A1).
           MOVE W-N TO W-N-E
           DISPLAY "O6 " W-N-E.
           EXIT PROGRAM.
       END PROGRAM G85F3806.
