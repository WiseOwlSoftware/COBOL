      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf38_03
      *> rules: [1989-AR-A.2.35.3-1, 1989-RV-A.2.35.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.35.3 AR1 - argument-1 zero (literal) and a positive
      *> integer (literal 17, identifier 32767) are accepted and used as
      *> the seed: restarting with seed 17 gives the same three values
      *> (§1989:A.2.35.3 AR2, AR4, §1989:A.2.35.4 RV2), line 1; a compiler
      *> refusing a seed or ignoring it fails that line.
      *> §1989:A.2.35.4 RV1 - every value returned (seeded and 100 unseeded
      *> follow-on references) is >= 0 and < 1, line 2 counts violations;
      *> R keeps an integer digit so a value of 1 or more is seen.
      *> No value is printed: the sequence is the implementor's (RV3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3803.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEED        PIC 9(5)     VALUE 32767.
       01  R           PIC S9V9(9).
       01  R1          PIC S9V9(9).
       01  R2          PIC S9V9(9).
       01  R3          PIC S9V9(9).
       01  S1          PIC S9V9(9).
       01  S2          PIC S9V9(9).
       01  S3          PIC S9V9(9).
       01  BAD         PIC 9(3)     VALUE ZERO.
       01  BAD-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION RANDOM (0).
           PERFORM P-CHECK.
           COMPUTE R = FUNCTION RANDOM (SEED).
           PERFORM P-CHECK.
           COMPUTE R1 = FUNCTION RANDOM (17).
           COMPUTE R2 = FUNCTION RANDOM.
           COMPUTE R3 = FUNCTION RANDOM.
           COMPUTE S1 = FUNCTION RANDOM (17).
           COMPUTE S2 = FUNCTION RANDOM.
           COMPUTE S3 = FUNCTION RANDOM.
           IF R1 = S1 AND R2 = S2 AND R3 = S3
               DISPLAY "SEED 17 SEQUENCE REPEATS"
           ELSE
               DISPLAY "SEED 17 SEQUENCE DIFFERS".
           MOVE R1 TO R. PERFORM P-CHECK.
           MOVE R2 TO R. PERFORM P-CHECK.
           MOVE R3 TO R. PERFORM P-CHECK.
           PERFORM P-NEXT 100 TIMES.
           MOVE BAD TO BAD-E
           DISPLAY "OUT OF RANGE " BAD-E.
           EXIT PROGRAM.
       P-NEXT.
           COMPUTE R = FUNCTION RANDOM.
           PERFORM P-CHECK.
       P-CHECK.
           IF R < 0 OR R NOT < 1
               ADD 1 TO BAD.
       END PROGRAM G85BF3803.
      *>--- test
      *> id: g85_f38_07
      *> rules: [1989-AR-A.2.35.3-2, 1989-RV-A.2.35.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.35.3 AR2 - a later reference with argument-1
      *> starts a new sequence; §1989:A.2.35.4 RV2 - one seed always
      *> gives the same sequence. Seed 5 starts sequence A (3 values,
      *> the 2nd and 3rd from references without argument-1,
      *> §1989:A.2.35.3 AR4); seed 17 then starts B (2 values); seed
      *> 5 again starts C and seed 17 again starts D. By AR2 each
      *> later seeded reference starts a fresh sequence rather than
      *> continuing the current one, and by RV2 that sequence is the
      *> one its seed gave before, so C = A and D = B (lines R1 and
      *> R2 pin both rules). No random value is printed: the
      *> sequence itself is the implementor's. A compiler that
      *> ignores a later seed, or seeds from a clock, prints
      *> DIFFERENT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3807.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-SEQS.
           02  W-A     PIC 9V9(17) OCCURS 3 TIMES.
           02  W-B     PIC 9V9(17) OCCURS 2 TIMES.
           02  W-C     PIC 9V9(17) OCCURS 3 TIMES.
           02  W-D     PIC 9V9(17) OCCURS 2 TIMES.
       01  W-SEED      PIC 99 VALUE 17.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-A (1) = FUNCTION RANDOM (5).
           COMPUTE W-A (2) = FUNCTION RANDOM.
           COMPUTE W-A (3) = FUNCTION RANDOM.
           COMPUTE W-B (1) = FUNCTION RANDOM (W-SEED).
           COMPUTE W-B (2) = FUNCTION RANDOM.
           COMPUTE W-C (1) = FUNCTION RANDOM (5).
           COMPUTE W-C (2) = FUNCTION RANDOM.
           COMPUTE W-C (3) = FUNCTION RANDOM.
           COMPUTE W-D (1) = FUNCTION RANDOM (W-SEED).
           COMPUTE W-D (2) = FUNCTION RANDOM.
           IF W-C (1) = W-A (1) AND W-C (2) = W-A (2)
               AND W-C (3) = W-A (3)
               DISPLAY "R1 SEED 5 RESTARTED SAME"
           ELSE
               DISPLAY "R1 SEED 5 RESTARTED DIFFERENT".
           IF W-D (1) = W-B (1) AND W-D (2) = W-B (2)
               DISPLAY "R2 SEED 17 RESTARTED SAME"
           ELSE
               DISPLAY "R2 SEED 17 RESTARTED DIFFERENT".
           EXIT PROGRAM.
       END PROGRAM G85F3807.
      *>--- test
      *> id: g85_bf42_04
      *> rules: [1989-AR-A.2.35.3-4]
      *> accept: [85]
      *>---
      *> §1989:A.2.35.3 AR4 - subsequent references without argument-1
      *> return the next number in the CURRENT sequence. With AR2 (a
      *> reference with argument-1 starts a new sequence) and §1989:A.2.35.4
      *> RV2 (a given seed always yields the same sequence):
      *>   seed 7, then 2 references       -> X1 X2
      *>   seed 8, then 1 reference        -> Y1
      *>   seed 7 again, then 2 references -> Z1 Z2: the k-th next number of
      *>     seed 7's sequence again, so Z1 = X1 and Z2 = X2
      *>   seed 8 again, then 1 reference  -> W1: the next number of the
      *>     CURRENT (seed 8) sequence, not seed 7's, so W1 = Y1
      *> Only equalities are pinned; the numbers themselves are the
      *> implementor's. A leg fails if an unseeded reference does not
      *> continue the sequence the last seeded reference started.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4204.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-S                    PIC 9V9(9).
       01  WS-X1                   PIC 9V9(9).
       01  WS-X2                   PIC 9V9(9).
       01  WS-Y1                   PIC 9V9(9).
       01  WS-Z1                   PIC 9V9(9).
       01  WS-Z2                   PIC 9V9(9).
       01  WS-W1                   PIC 9V9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-S = FUNCTION RANDOM (7).
           COMPUTE WS-X1 = FUNCTION RANDOM.
           COMPUTE WS-X2 = FUNCTION RANDOM.
           COMPUTE WS-S = FUNCTION RANDOM (8).
           COMPUTE WS-Y1 = FUNCTION RANDOM.
           COMPUTE WS-S = FUNCTION RANDOM (7).
           COMPUTE WS-Z1 = FUNCTION RANDOM.
           COMPUTE WS-Z2 = FUNCTION RANDOM.
           COMPUTE WS-S = FUNCTION RANDOM (8).
           COMPUTE WS-W1 = FUNCTION RANDOM.
           IF WS-Z1 = WS-X1
               DISPLAY "SEED 7 NEXT 1 SAME"
           ELSE
               DISPLAY "SEED 7 NEXT 1 DIFFERS".
           IF WS-Z2 = WS-X2
               DISPLAY "SEED 7 NEXT 2 SAME"
           ELSE
               DISPLAY "SEED 7 NEXT 2 DIFFERS".
           IF WS-W1 = WS-Y1
               DISPLAY "SEED 8 NEXT 1 SAME"
           ELSE
               DISPLAY "SEED 8 NEXT 1 DIFFERS".
           EXIT PROGRAM.
       END PROGRAM G85BF4204.
      *>--- test
      *> id: 1989-FMT-A_2_35_2
      *> rules: [1989-FMT-A.2.35.2]
      *> portable: unverified
      *>---
      *> §1989:A.2.35.2 (THE RANDOM FUNCTION). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1504 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(8).
       PROCEDURE DIVISION.
       P1.
           COMPUTE X = FUNCTION RANDOM (1, 2).
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1989-GR-A_2_35_1-p1
      *> rules: [1989-GR-A.2.35.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.35.1 p1 (THE RANDOM FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21RND.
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
           COMPUTE R = FUNCTION RANDOM(5).
           IF NOT (R >= 0 AND R < 1)
               DISPLAY "BAD RND1" MOVE 1 TO E.
           COMPUTE W = FUNCTION RANDOM.
           IF NOT (W >= 0 AND W < 1)
               DISPLAY "BAD RND2" MOVE 1 TO E.
           COMPUTE W = FUNCTION RANDOM(5).
           IF NOT (W = R)
               DISPLAY "BAD RND3" MOVE 1 TO E.
           COMPUTE W = FUNCTION RANDOM + 0.
           IF E = 0 DISPLAY "S21RND OK" ELSE DISPLAY "S21RND FAIL".
           EXIT PROGRAM.
       END PROGRAM S21RND.
      *>--- test
      *> id: g85_f39_01
      *> rules: [1989-RV-A.2.35.4-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.35.4 RV3 - the seeds 0 through 32767 are inside the
      *> subset of argument-1 values "that will yield distinct
      *> sequences of pseudo-random numbers". Four seeds of that floor
      *> (0, 1, 16384, 32767) each start a sequence (§1989:A.2.35.3
      *> AR1); its next two numbers come from references without
      *> argument-1 (§1989:A.2.35.3 AR4). Every pair of the four
      *> sequences must differ, so all six pairs print DISTINCT. No
      *> pseudo-random value is printed: RV3 leaves the sequences
      *> themselves to the implementor. A leg fails when two seeds of
      *> the floor alias one sequence (a seed ignored, or masked to
      *> fewer than 15 bits).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3901.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SEED-TABLE.
           02  SEED-VAL    PIC 9(5) OCCURS 4 TIMES.
       01  SEQ-TABLE.
           02  SEQ         OCCURS 4 TIMES.
               03  SEQ-V   PIC 9V9(15) OCCURS 3 TIMES.
       01  I               PIC 9.
       01  J               PIC 9.
       01  K               PIC 9.
       01  DIFF-FLAG       PIC X.
       01  SEED-VAL-E1 PIC ZZZZ9.
       01  SEED-VAL-E2 PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO SEED-VAL (1).
           MOVE 1 TO SEED-VAL (2).
           MOVE 16384 TO SEED-VAL (3).
           MOVE 32767 TO SEED-VAL (4).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               COMPUTE SEQ-V (I 1) = FUNCTION RANDOM (SEED-VAL (I))
               COMPUTE SEQ-V (I 2) = FUNCTION RANDOM
               COMPUTE SEQ-V (I 3) = FUNCTION RANDOM
           END-PERFORM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               COMPUTE J = I + 1
               PERFORM COMPARE-PAIR UNTIL J > 4
           END-PERFORM.
           EXIT PROGRAM.
       COMPARE-PAIR.
           MOVE "N" TO DIFF-FLAG.
           PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3
               IF SEQ-V (I K) NOT = SEQ-V (J K)
                   MOVE "Y" TO DIFF-FLAG
               END-IF
           END-PERFORM.
           IF DIFF-FLAG = "Y"
               MOVE SEED-VAL (I) TO SEED-VAL-E1
               MOVE SEED-VAL (J) TO SEED-VAL-E2
               DISPLAY "SEEDS " SEED-VAL-E1 " " SEED-VAL-E2
                   " DISTINCT"
           ELSE
               MOVE SEED-VAL (I) TO SEED-VAL-E1
               MOVE SEED-VAL (J) TO SEED-VAL-E2
               DISPLAY "SEEDS " SEED-VAL-E1 " " SEED-VAL-E2
                   " SAME"
           END-IF.
           ADD 1 TO J.
       END PROGRAM G85F3901.
