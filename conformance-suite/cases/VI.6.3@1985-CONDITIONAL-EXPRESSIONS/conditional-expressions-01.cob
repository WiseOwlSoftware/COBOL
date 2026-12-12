      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VI_6_3_2-T1_1
      *> rules: [1985-GR-VI.6.3.2-T1.1, 1985-GR-VI.6.3.2-T1.2, 1985-GR-VI.6.3.2-p1, 1985-GR-VI.6.3.2.1-p1, 1985-GR-VI.6.3.2.3-p1, 1985-GR-VI.6.3.2.3-p2, 1985-SR-VI.6.3.2.2-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.2 Table 1 row 1; §1985:VI.6.3.2 Table 1 row 2;
      *> §1985:VI.6.3.2 p1; §1985:VI.6.3.2.1 p1; §1985:VI.6.3.2.3 p1;
      *> §1985:VI.6.3.2.3 p2; §1985:VI.6.3.2.2 p1 (CONDITIONAL
      *> EXPRESSIONS). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-11.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * s-11 probe c1-logic (PB5453), fixed form, run at --std 85.
      * VI.6.3.2 truth values of AND, OR, NOT; VI.6.3.2.1 negation
      * and a parenthesized negated condition; VI.6.3.2.2 combined
      * conditions of several AND/OR terms; VI.6.3.2.3 precedence
      * NOT, AND, OR and parentheses departing from it; Table 1
      * permitted element pairs (OR NOT, AND (, NOT (, ( NOT, ( (,
      * ) ), ) AND, ) OR, simple first/last, ( first, ) last).
      * Expected (derived by hand from the 1985 text):
      *   AND FFFT  OR FTTT  NOT TF  PNOT TF  NOTP TF
      *   PREC FTFFTTTT  PAREN FTFFFTFT  EQV 00
      *   COMB TFFT  NEST T
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C1LOGIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X       PIC 9.
       01  Y       PIC 9.
       01  Z       PIC 9.
       01  N       PIC 99.
       01  S-AND   PIC X(4).
       01  S-OR    PIC X(4).
       01  S-NOT   PIC X(2).
       01  S-PNOT  PIC X(2).
       01  S-NOTP  PIC X(2).
       01  S-PREC  PIC X(8).
       01  S-PAR   PIC X(8).
       01  S-COMB  PIC X(4).
       01  S-NEST  PIC X.
       01  BAD     PIC 99 VALUE 0.
       01  BAD-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING X FROM 0 BY 1 UNTIL X > 1
             PERFORM VARYING Y FROM 0 BY 1 UNTIL Y > 1
               COMPUTE N = X * 2 + Y + 1
               IF X = 1 AND Y = 1
                   MOVE "T" TO S-AND (N:1)
               ELSE
                   MOVE "F" TO S-AND (N:1)
               END-IF
               IF X = 1 OR Y = 1
                   MOVE "T" TO S-OR (N:1)
               ELSE
                   MOVE "F" TO S-OR (N:1)
               END-IF
             END-PERFORM
           END-PERFORM.
           PERFORM VARYING X FROM 0 BY 1 UNTIL X > 1
               COMPUTE N = X + 1
               IF NOT X = 1
                   MOVE "T" TO S-NOT (N:1)
               ELSE
                   MOVE "F" TO S-NOT (N:1)
               END-IF
               IF (NOT X = 1)
                   MOVE "T" TO S-PNOT (N:1)
               ELSE
                   MOVE "F" TO S-PNOT (N:1)
               END-IF
               IF NOT (X = 1)
                   MOVE "T" TO S-NOTP (N:1)
               ELSE
                   MOVE "F" TO S-NOTP (N:1)
               END-IF
           END-PERFORM.
           PERFORM VARYING X FROM 0 BY 1 UNTIL X > 1
            PERFORM VARYING Y FROM 0 BY 1 UNTIL Y > 1
             PERFORM VARYING Z FROM 0 BY 1 UNTIL Z > 1
               COMPUTE N = X * 4 + Y * 2 + Z + 1
               IF X = 1 OR NOT Y = 1 AND Z = 1
                   MOVE "T" TO S-PREC (N:1)
                   IF NOT (X = 1 OR ((NOT Y = 1) AND Z = 1))
                       ADD 1 TO BAD
                   END-IF
               ELSE
                   MOVE "F" TO S-PREC (N:1)
                   IF X = 1 OR ((NOT Y = 1) AND Z = 1)
                       ADD 1 TO BAD
                   END-IF
               END-IF
               IF (X = 1 OR (NOT Y = 1)) AND Z = 1
                   MOVE "T" TO S-PAR (N:1)
               ELSE
                   MOVE "F" TO S-PAR (N:1)
               END-IF
             END-PERFORM
            END-PERFORM
           END-PERFORM.
      * combined: c1 AND c2 OR c3 AND c4 = (c1 AND c2) OR (c3 AND c4)
           MOVE 1 TO X Y. MOVE 0 TO Z.
           IF X = 1 AND Y = 1 OR Z = 1 AND X = 0
               MOVE "T" TO S-COMB (1:1)
           ELSE
               MOVE "F" TO S-COMB (1:1).
           IF X = 0 AND Y = 1 OR Z = 1 AND X = 1
               MOVE "T" TO S-COMB (2:1)
           ELSE
               MOVE "F" TO S-COMB (2:1).
           IF X = 1 AND Y = 0 AND Z = 0
               MOVE "T" TO S-COMB (3:1)
           ELSE
               MOVE "F" TO S-COMB (3:1).
           IF X = 0 OR Y = 0 OR Z = 0
               MOVE "T" TO S-COMB (4:1)
           ELSE
               MOVE "F" TO S-COMB (4:1).
      * Table 1 pairs: NOT ( , ( ( , ( NOT , OR NOT , ) ) , ) AND
           IF NOT ( ( X = 0 OR NOT Y = 1 ) AND ( Z = 1 ) )
               MOVE "T" TO S-NEST
           ELSE
               MOVE "F" TO S-NEST.
           DISPLAY "AND " S-AND "  OR " S-OR "  NOT " S-NOT
               "  PNOT " S-PNOT "  NOTP " S-NOTP.
           MOVE BAD TO BAD-E
           DISPLAY "PREC " S-PREC "  PAREN " S-PAR "  EQV " BAD-E.
           DISPLAY "COMB " S-COMB "  NEST " S-NEST.
           EXIT PROGRAM.
       END PROGRAM C1LOGIC.
      *>--- test
      *> id: pb5123_logical_not_before_relop
      *> rules: [1985-GR-VI.6.3.3-L2.1, 1985-GR-VI.6.3.3-L2.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5123. §1985:VI.6.3.3 reads the NOT of an
      *> abbreviated combined relation condition by the word after it.
      *> GRL2.1: "If the word immediately following NOT is GREATER, >,
      *> LESS, <, EQUAL, =, then the NOT participates as part of the
      *> relational operator; otherwise," GRL2.2: "The NOT is
      *> interpreted as a logical operator and, therefore, the implied
      *> insertion of subject or relational operator results in a
      *> negated relation condition." So before >=, <= or IS the NOT
      *> negates the abbreviated relation, and the operator it states
      *> is the last stated relational operator, the one inserted into
      *> a later bare object (the insertion rule of the same clause):
      *>   A > B AND NOT >= C OR D  is
      *>   ((A > B) AND (NOT (A >= C))) OR (A >= D).
      *> T1-T7 are the ordinary readings (NOT part of the operator,
      *> or NOT before a bare object). T8-T10 fail if NOT >= is
      *> refused or if the carried operator is the negated one (T8:
      *> A >= D is true, A < D false). T11-T12 are the same for <=.
      *> T13 fails if NOT IS > is refused or carries NOT > (A > D is
      *> true, A NOT > D false). ISO 2002 prohibited NOT before >=
      *> and <= (§2002:F.1 item 22) and read NOT IS > with the NOT
      *> part of the operator (§2002:8.8.4.2.4.3 GR2b, T13 FALSE
      *> there), so the program is 85's alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5123A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  B PIC 9.
       01  C PIC 9.
       01  D PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO B. MOVE 5 TO C.
           IF NOT A = B OR C DISPLAY "T1 TRUE"
           ELSE DISPLAY "T1 FALSE".
           MOVE 3 TO B. MOVE 5 TO C.
           IF NOT A = B OR C DISPLAY "T2 TRUE"
           ELSE DISPLAY "T2 FALSE".
           MOVE 5 TO B. MOVE 3 TO C.
           IF NOT A = B OR C DISPLAY "T3 TRUE"
           ELSE DISPLAY "T3 FALSE".
           MOVE 7 TO B. MOVE 8 TO C. MOVE 3 TO D.
           IF NOT (A NOT > B AND C AND NOT D) DISPLAY "T4 TRUE"
           ELSE DISPLAY "T4 FALSE".
           MOVE 9 TO D.
           IF NOT (A NOT > B AND C AND NOT D) DISPLAY "T5 TRUE"
           ELSE DISPLAY "T5 FALSE".
           MOVE 3 TO B. MOVE 5 TO C.
           IF A = B OR NOT C DISPLAY "T6 TRUE"
           ELSE DISPLAY "T6 FALSE".
           MOVE 4 TO C.
           IF A = B OR NOT C DISPLAY "T7 TRUE"
           ELSE DISPLAY "T7 FALSE".
           MOVE 9 TO B. MOVE 1 TO C. MOVE 3 TO D.
           IF A > B AND NOT >= C OR D DISPLAY "T8 TRUE"
           ELSE DISPLAY "T8 FALSE".
           MOVE 1 TO B. MOVE 6 TO C. MOVE 7 TO D.
           IF A > B AND NOT >= C OR D DISPLAY "T9 TRUE"
           ELSE DISPLAY "T9 FALSE".
           MOVE 1 TO B. MOVE 5 TO C. MOVE 7 TO D.
           IF A > B AND NOT >= C OR D DISPLAY "T10 TRUE"
           ELSE DISPLAY "T10 FALSE".
           MOVE 1 TO B. MOVE 4 TO C.
           IF A > B AND NOT <= C DISPLAY "T11 TRUE"
           ELSE DISPLAY "T11 FALSE".
           MOVE 5 TO C.
           IF A > B AND NOT <= C DISPLAY "T12 TRUE"
           ELSE DISPLAY "T12 FALSE".
           MOVE 9 TO B. MOVE 6 TO C. MOVE 3 TO D.
           IF A > B AND NOT IS > C OR D DISPLAY "T13 TRUE"
           ELSE DISPLAY "T13 FALSE".
           EXIT PROGRAM.
       END PROGRAM PB5123A.
      *>--- test
      *> id: pb5784_not_not_abbreviated_relation_85
      *> rules: [1985-GR-VI.6.3.3-L2.1, 1985-GR-VI.6.3.3-L2.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5784 - §1985:VI.6.3.3 GRL2.1: "If the word immediately
      *> following NOT is GREATER, >, LESS, <, EQUAL, =, then the NOT
      *> participates as part of the relational operator; otherwise,"
      *> GRL2.2: "The NOT is interpreted as a logical operator". In
      *> A > B OR NOT NOT < C the first NOT is followed by NOT, so it is
      *> the logical operator; the second is followed by <, so it is part
      *> of the relational operator: A > B OR NOT (A NOT < C), the same
      *> condition as A > B OR NOT IS NOT < C. A = 1, B = 5, C = 3:
      *>   T1  A > B false; A NOT < C (1 >= 3) false; NOT of it true: T1.
      *>   T2  the IS-spelled control: T2.
      *>   T3  A = 1, Z = 0: A NOT < Z true, so NOT of it false and
      *>       A > B false: F3.
      *> The defect refused the first form (COBOL0001 near NOT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5784NN85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 5.
       01 C PIC 9 VALUE 3.
       01 Z PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           IF A > B OR NOT NOT < C
               DISPLAY "T1"
           ELSE
               DISPLAY "F1"
           END-IF.
           IF A > B OR NOT IS NOT < C
               DISPLAY "T2"
           ELSE
               DISPLAY "F2"
           END-IF.
           IF A > B OR NOT NOT < Z
               DISPLAY "T3"
           ELSE
               DISPLAY "F3"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB5784NN85.
      *>--- test
      *> id: 1985-GR-VI_6_3_3-L2_2
      *> rules: [1985-GR-VI.6.3.3-L2.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.3 GRL2.2 (CONDITIONAL EXPRESSIONS). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witnesses-85m
      *> drafting pass (a first draft for a 1985 rule no pass had
      *> drafted, its expectation derived from the rule's text and its
      *> citations checked with cite.py) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABBREV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9.
       01  B PIC 9.
       01  C PIC 9.
       01  D PIC 9.
       01  R PIC X(5).
       01  A-E PIC X.
       01  B-E PIC X.
       01  C-E PIC X.
       01  D-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A. MOVE 3 TO B. MOVE 7 TO C. MOVE 4 TO D.
           PERFORM EVAL-PARA.
           MOVE 2 TO A. MOVE 3 TO B. MOVE 1 TO C. MOVE 9 TO D.
           PERFORM EVAL-PARA.
           MOVE 5 TO A. MOVE 5 TO B. MOVE 5 TO C. MOVE 5 TO D.
           PERFORM EVAL-PARA.
           MOVE 3 TO A. MOVE 5 TO B. MOVE 6 TO C. MOVE 1 TO D.
           PERFORM EVAL-PARA.
           MOVE 5 TO A. MOVE 5 TO B. MOVE 7 TO C. MOVE 9 TO D.
           PERFORM EVAL-PARA.
           EXIT PROGRAM.
       EVAL-PARA.
           MOVE "FFFFF" TO R.
           IF A > B AND NOT < C OR D
               MOVE "T" TO R (1:1).
           IF A NOT EQUAL B OR C
               MOVE "T" TO R (2:1).
           IF NOT A = B OR C
               MOVE "T" TO R (3:1).
           IF NOT (A GREATER B OR < C)
               MOVE "T" TO R (4:1).
           IF NOT (A NOT > B AND C AND NOT D)
               MOVE "T" TO R (5:1).
           MOVE A TO A-E
           MOVE B TO B-E
           MOVE C TO C-E
           MOVE D TO D-E
           DISPLAY A-E B-E C-E D-E " " R.
       END PROGRAM ABBREV.
      *>--- test
      *> id: 1985-GR-VI_6_3_3-p3
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.3 p3 (CONDITIONAL EXPRESSIONS). A refusal: the
      *> rule forbids line 15 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 REFUSAL probe c3-insert-not-not (PB5453), --std 85.
      * Control: c3-insert-control.cob (only the IF line differs).
      * VI.6.3.3 p3: the result of the implied insertion must comply
      * with Table 1. In A = 1 AND NOT NOT 2 neither NOT is followed
      * by a relational operator, so both are logical (VI.6.3.3
      * L2.2) and the insertion yields NOT NOT A = 2, which Table 1
      * row 3 bars. Expected: refused at --std 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C3INS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = 1 AND NOT NOT 2
               DISPLAY "T"
           ELSE
               DISPLAY "F"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-VI_6_3_3-p5
      *> rules: [1985-GR-VI.6.3.3-p5, 1985-SR-VI.6.3.3-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.3 p5; §1985:VI.6.3.3 p1 (CONDITIONAL EXPRESSIONS).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-11.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-11 probe c2-abbrev-examples (PB5453), fixed form, --std 85.
      * The five examples of VI.6.3.3 ("Some examples of abbreviated
      * combined and negated combined relation conditions and
      * expanded equivalents follow"), each run over all 81 tuples of
      * A..D in 1..3 and compared with its printed expansion; the
      * count of disagreements must be 00 on every line.
      * Expected: X1 00  X2 00  X3 00  X4 00  X5 00
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2ABBRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9.
       01  B       PIC 9.
       01  C       PIC 9.
       01  D       PIC 9.
       01  T1      PIC 9.
       01  T2      PIC 9.
       01  BADS.
           05  BAD PIC 99 OCCURS 5 TIMES.
       01  BAD-E1 PIC Z9.
       01  BAD-E2 PIC Z9.
       01  BAD-E3 PIC Z9.
       01  BAD-E4 PIC Z9.
       01  BAD-E5 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO BAD (1) BAD (2) BAD (3) BAD (4) BAD (5).
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
            PERFORM VARYING B FROM 1 BY 1 UNTIL B > 3
             PERFORM VARYING C FROM 1 BY 1 UNTIL C > 3
              PERFORM VARYING D FROM 1 BY 1 UNTIL D > 3
               PERFORM CHECK-ALL
              END-PERFORM
             END-PERFORM
            END-PERFORM
           END-PERFORM.
           MOVE BAD (1) TO BAD-E1
           MOVE BAD (2) TO BAD-E2
           MOVE BAD (3) TO BAD-E3
           MOVE BAD (4) TO BAD-E4
           MOVE BAD (5) TO BAD-E5
           DISPLAY "X1 " BAD-E1 "  X2 " BAD-E2 "  X3 " BAD-E3
               "  X4 " BAD-E4 "  X5 " BAD-E5.
           EXIT PROGRAM.
       CHECK-ALL.
           MOVE 0 TO T1 T2.
           IF A > B AND NOT < C OR D MOVE 1 TO T1.
           IF ((A > B) AND (A NOT < C)) OR (A NOT < D) MOVE 1 TO T2.
           IF T1 NOT = T2 ADD 1 TO BAD (1).
           MOVE 0 TO T1 T2.
           IF A NOT EQUAL B OR C MOVE 1 TO T1.
           IF (A NOT EQUAL B) OR (A NOT EQUAL C) MOVE 1 TO T2.
           IF T1 NOT = T2 ADD 1 TO BAD (2).
           MOVE 0 TO T1 T2.
           IF NOT A = B OR C MOVE 1 TO T1.
           IF (NOT (A = B)) OR (A = C) MOVE 1 TO T2.
           IF T1 NOT = T2 ADD 1 TO BAD (3).
           MOVE 0 TO T1 T2.
           IF NOT (A GREATER B OR < C) MOVE 1 TO T1.
           IF NOT ((A GREATER B) OR (A < C)) MOVE 1 TO T2.
           IF T1 NOT = T2 ADD 1 TO BAD (4).
           MOVE 0 TO T1 T2.
           IF NOT (A NOT > B AND C AND NOT D) MOVE 1 TO T1.
           IF NOT ((((A NOT > B) AND (A NOT > C))
               AND (NOT (A NOT > D)))) MOVE 1 TO T2.
           IF T1 NOT = T2 ADD 1 TO BAD (5).
       END PROGRAM C2ABBRV.
      *>--- test
      *> id: g85_bf15_02
      *> rules: [1985-GR-VI.6.3.4-1, 1985-GR-VI.6.3.4-2, 1985-GR-VI.6.3.4-p1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.4 GR1 - connected conditions of a level are
      *> evaluated left to right and evaluation stops once the truth
      *> value is known; §1985:VI.6.3.4 GR2 - values are established
      *> for arithmetic expressions and functions, and negated
      *> conditions are evaluated, only if and when needed.
      *> The probe is FUNCTION RANDOM with a seed: "If a subsequent
      *> reference specifies argument-1, a new sequence of
      *> pseudo-random numbers is started" (§1989:A.2.35.3 AR2) and
      *> "For a given seed value on a given implementation, the
      *> sequence of pseudo-random numbers will always be the same"
      *> (§1989:A.2.35.4 RV2), so the next unseeded RANDOM tells which
      *> seed was applied last. R-REF is the second number of the
      *> seed-5 sequence. SEQ=5 means the last seed was 5, SEQ=X not.
      *> L1 seed 5; F = 1 OR RANDOM(7)*10+1 < 20: true at once, the
      *>    expression is never evaluated -> TRUE SEQ=5   (GR1, GR2)
      *> L2 seed 5; F = 2 AND RANDOM(7) < 2: false at once -> FALSE
      *>    SEQ=5                                            (GR1)
      *> L3 seed 7; F = 2 OR RANDOM(5) < 2: the second condition is
      *>    needed and evaluated -> TRUE SEQ=5             (GR1, GR2)
      *> L4 seed 9; RANDOM(7) < 2 AND RANDOM(5) < 2: left to right, so
      *>    5 is the last seed -> TRUE SEQ=5                   (GR1)
      *> L5 seed 5; F = 1 OR NOT RANDOM(7) > 2: the negated condition
      *>    is not needed -> TRUE SEQ=5                        (GR2)
      *> L6 seed 7; F = 2 OR NOT RANDOM(5) > 2: needed, evaluated ->
      *>    TRUE SEQ=5                                         (GR2)
      *> L7 seed 5; (F = 2 AND RANDOM(7) < 2) OR F = 1: the inner
      *>    level ends at F = 2 -> TRUE SEQ=5                  (GR1)
      *> Any leg that evaluates a skipped condition, or evaluates
      *> right to left, ends on another seed and prints SEQ=X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1502.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F      PIC 9 VALUE 1.
       01  R-TMP  PIC 9V9(9).
       01  R-REF  PIC 9V9(9).
       01  R-GOT  PIC 9V9(9).
       01  TV     PIC X(5).
       01  SQ     PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R-TMP = FUNCTION RANDOM (5).
           COMPUTE R-REF = FUNCTION RANDOM.
      * L1
           COMPUTE R-TMP = FUNCTION RANDOM (5).
           IF F = 1 OR FUNCTION RANDOM (7) * 10 + 1 < 20
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L1 " TV " SEQ=" SQ.
      * L2
           COMPUTE R-TMP = FUNCTION RANDOM (5).
           IF F = 2 AND FUNCTION RANDOM (7) < 2
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L2 " TV " SEQ=" SQ.
      * L3
           COMPUTE R-TMP = FUNCTION RANDOM (7).
           IF F = 2 OR FUNCTION RANDOM (5) < 2
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L3 " TV " SEQ=" SQ.
      * L4
           COMPUTE R-TMP = FUNCTION RANDOM (9).
           IF FUNCTION RANDOM (7) < 2 AND FUNCTION RANDOM (5) < 2
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L4 " TV " SEQ=" SQ.
      * L5
           COMPUTE R-TMP = FUNCTION RANDOM (5).
           IF F = 1 OR NOT FUNCTION RANDOM (7) > 2
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L5 " TV " SEQ=" SQ.
      * L6
           COMPUTE R-TMP = FUNCTION RANDOM (7).
           IF F = 2 OR NOT FUNCTION RANDOM (5) > 2
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L6 " TV " SEQ=" SQ.
      * L7
           COMPUTE R-TMP = FUNCTION RANDOM (5).
           IF (F = 2 AND FUNCTION RANDOM (7) < 2) OR F = 1
               MOVE "TRUE" TO TV
           ELSE
               MOVE "FALSE" TO TV.
           PERFORM CHECK-SEQ.
           DISPLAY "L7 " TV " SEQ=" SQ.
           EXIT PROGRAM.
       CHECK-SEQ.
           COMPUTE R-GOT = FUNCTION RANDOM.
           IF R-GOT = R-REF
               MOVE "5" TO SQ
           ELSE
               MOVE "X" TO SQ.
       END PROGRAM G85BF1502.
      *>--- test
      *> id: pb5924-logop-space-required-85
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.2 (cite.py: OK): "The logical operators must be preceded by a space and followed by a space"
      *> A logical operator written without a space before or after it ("(A = 1)AND(B = 2)")
      *> is refused at 85. Refused COBOL7672 since PB5989.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPNS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF (A = 1)AND(B = 2)
               DISPLAY "BOTH"
           END-IF.
           STOP RUN.
      *>--- test
      *> id: pb5924-logop-spaced-runs-85
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.6.3.2 (cite.py: OK): "The logical operators must be preceded by a space and followed by a space"
      *> AND, OR and NOT each set off by spaces, next to parentheses, compile
      *> and evaluate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF (A = 1) AND (B = 2)
               DISPLAY "BOTH"
           END-IF.
           IF A = 1 AND NOT (B = 3)
               DISPLAY "NOT-B3"
           END-IF.
           IF (A = 2) OR (B = 2)
               DISPLAY "EITHER"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM LOGOPSP.
      *>--- test
      *> id: 1985-SR-VI_6_3_3-2
      *> rules: [1985-SR-VI.6.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.3.3 SR2 (CONDITIONAL EXPRESSIONS). A refusal: the
      *> rule forbids line 10 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 1.
       01 B PIC 9 VALUE 2.
       01 C PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           IF A = B XOR C
               DISPLAY "XOR-ACCEPTED"
           ELSE
               DISPLAY "XOR-ACCEPTED-FALSE"
           END-IF
           STOP RUN.
      *>--- test
      *> id: g85_f11_02
      *> rules: [1985-SR-VI.6.3.3-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.3.3 SR2 - omission of subject AND relational
      *> operator in an abbreviated combined relation condition. "The
      *> effect of using such abbreviations is as if the last preceding
      *> stated subject were inserted in place of the omitted subject,
      *> and the last stated relational operator were inserted in place
      *> of the omitted relational operator." "This insertion of an
      *> omitted subject and/or relational operator terminates once a
      *> complete simple condition is encountered within a complex
      *> condition." A=5 B=3 C=7 D=9 E=5; expansions:
      *>   T1 A = B OR E           (A=B) OR (A=E)            Y
      *>   T2 A = B OR C           (A=B) OR (A=C)            N
      *>   T3 A > B AND < C AND D  (A>B) AND (A<C) AND (A<D) Y
      *>      (both forms; D takes the LAST stated operator <, not >)
      *>   T4 A = B OR C = D OR E  (A=B) OR (C=D) OR (C=E)   N
      *>      (C = D is complete: insertion restarts from C, not A)
      *>   T5 A < B OR > C OR B    (A<B) OR (A>C) OR (A>B)   Y
      *>   T6 A IS NOT LESS THAN B AND C
      *>                           (A NOT < B) AND (A NOT < C) N
      *>   T7 A = B + 2 AND C - 2  (A=B+2) AND (A=C-2)       Y
      *> Each leg fails if the wrong subject or operator is inserted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1102.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9 VALUE 5.
       01  B  PIC 9 VALUE 3.
       01  C  PIC 9 VALUE 7.
       01  D  PIC 9 VALUE 9.
       01  E  PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A = B OR E
               DISPLAY "T1 Y"
           ELSE
               DISPLAY "T1 N".
           IF A = B OR C
               DISPLAY "T2 Y"
           ELSE
               DISPLAY "T2 N".
           IF A > B AND < C AND D
               DISPLAY "T3 Y"
           ELSE
               DISPLAY "T3 N".
           IF A = B OR C = D OR E
               DISPLAY "T4 Y"
           ELSE
               DISPLAY "T4 N".
           IF A < B OR > C OR B
               DISPLAY "T5 Y"
           ELSE
               DISPLAY "T5 N".
           IF A IS NOT LESS THAN B AND C
               DISPLAY "T6 Y"
           ELSE
               DISPLAY "T6 N".
           IF A = B + 2 AND C - 2
               DISPLAY "T7 Y"
           ELSE
               DISPLAY "T7 N".
           EXIT PROGRAM.
       END PROGRAM G85F1102.
      *>--- test
      *> id: pb5861_not_not_relation_sweep_85
      *> rules: [1985-SR-VI.6.3.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5861 - §1985:VI.6.3.3 GRL2.1: "then the NOT
      *> participates as part of the relational operator" when the word
      *> after it is GREATER, >, LESS, <, EQUAL or =; otherwise GRL2.2:
      *> "The NOT is interpreted as a logical operator". In AND NOT NOT
      *> < 5 the word after the first NOT is NOT, so the first is the
      *> logical operator and NOT < the relational operator: A > 1 AND
      *> NOT (A NOT < 5). The stated operator is carried on (SR2), and
      *> SR2's table 1 bars only two LOGICAL NOTs. A = 3:
      *>   S1 AND NOT NOT > 5            NOT (3 NOT > 5)  = F
      *>   S2 AND NOT NOT GREATER THAN 2 NOT (3 NOT > 2)  = T
      *>   S3 AND NOT NOT LESS 2         NOT (3 NOT < 2)  = F
      *>   S4 AND NOT NOT = 3            NOT (3 NOT = 3)  = T
      *>   S5 AND NOT NOT EQUAL TO 4     NOT (3 NOT = 4)  = F
      *>   S6 AND NOT NOT LESS THAN 5    NOT (3 NOT < 5)  = T
      *>   S7 A > 5 OR NOT NOT < 2       F OR NOT (T)     = F
      *>   S8 A > 5 OR NOT NOT < 5       F OR NOT (F)     = T
      *>   S9 ... NOT NOT < 5 AND 4      T AND T AND (3 NOT < 4) = F
      *>   SA A = 9 OR 3 AND NOT NOT < 5 F OR (T AND T)   = T
      *>   SB the S6 condition in parentheses             = T
      *>   SC under EVALUATE TRUE WHEN                    = T
      *>   SD PERFORM UNTIL K > 0 AND NOT NOT > 2: K > 2, so K = 3
      *>   SE SEARCH WHEN E (X) > 1 AND NOT NOT < 4: E = 1 2 3 4 5,
      *>      the first E > 1 with E < 4 is E (2) = 2
      *> The defect refused every NOT NOT form (COBOL0001 near NOT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5861A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  A PIC 9 VALUE 3.
       77  K PIC 9 VALUE 0.
       01  TV PIC X(5) VALUE "12345".
       01  TR REDEFINES TV.
           05  E PIC 9 OCCURS 5 INDEXED BY X.
       01  K-E PIC X.
       01  E-E1 PIC X.
       PROCEDURE DIVISION.
       P1.
           IF A > 1 AND NOT NOT > 5
           DISPLAY "S1 T" ELSE
           DISPLAY "S1 F".
           IF A > 1 AND NOT NOT GREATER THAN 2
               DISPLAY "S2 T" ELSE
               DISPLAY "S2 F".
           IF A > 1 AND NOT NOT LESS 2
           DISPLAY "S3 T"
               ELSE
               DISPLAY "S3 F".
           IF A > 1 AND NOT NOT = 3
           DISPLAY "S4 T" ELSE
           DISPLAY "S4 F".
           IF A > 1 AND NOT NOT EQUAL TO 4
           DISPLAY "S5 T"
               ELSE
               DISPLAY "S5 F".
           IF A > 1 AND NOT NOT LESS THAN 5
           DISPLAY "S6 T"
               ELSE
               DISPLAY "S6 F".
           IF A > 5 OR NOT NOT < 2
           DISPLAY "S7 T" ELSE
           DISPLAY "S7 F".
           IF A > 5 OR NOT NOT < 5
           DISPLAY "S8 T" ELSE
           DISPLAY "S8 F".
           IF A > 1 AND NOT NOT < 5 AND 4
           DISPLAY "S9 T"
               ELSE
               DISPLAY "S9 F".
           IF A = 9 OR 3 AND NOT NOT < 5
           DISPLAY "SA T"
               ELSE
               DISPLAY "SA F".
           IF (A > 1 AND NOT NOT LESS THAN 5)
           DISPLAY "SB T"
               ELSE
               DISPLAY "SB F".
           EVALUATE TRUE
               WHEN A > 1 AND NOT NOT < 5
               DISPLAY "SC T"
               WHEN OTHER
               DISPLAY "SC F"
           END-EVALUATE.
           PERFORM P2 UNTIL K > 0 AND NOT NOT > 2.
           MOVE K TO K-E
           DISPLAY "SD " K-E.
           SET X TO 1.
           SEARCH E AT END
           DISPLAY "SE END"
               WHEN E (X) > 1 AND NOT NOT < 4
               MOVE E (X) TO E-E1
               DISPLAY "SE " E-E1.
           EXIT PROGRAM.
       P2.
           ADD 1 TO K.
       END PROGRAM PB5861A.
