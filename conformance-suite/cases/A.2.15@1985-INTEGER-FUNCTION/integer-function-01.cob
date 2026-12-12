      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_l1_integer_floor_85
      *> rules: [1989-AR-A.2.15.3-1, 1989-FMT-A.2.15.2, 1989-FMT-A.2.18.2, 1989-RV-A.2.15.4-1, 1989-RV-A.2.18.4-1, 1989-RV-A.2.18.4-2, 1989-RV-A.2.18.4-3]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_integer_floor_85, whose
      *>   rows are the later editions' successors of the 1985
      *>   rows named in `rules`.
      *>   §1989:A.2.15.3 AR1 "Argument-1 must be class numeric."
      *>   1989-FMT-A.2.15.2: the general format of clause
      *>     A.2.15.2 of the 1985 standard (the row's own id).
      *>   1989-FMT-A.2.18.2: the general format of clause
      *>     A.2.18.2 of the 1985 standard (the row's own id).
      *>   §1989:A.2.15.4 RV1 "The returned value is the greatest
      *>     integer less than or equal to the value"
      *>   §1989:A.2.18.4 RV1 "If the value of argument-1 is zero,
      *>     the returned value is zero."
      *>   §1989:A.2.18.4 RV2 "If the value of argument-1 is
      *>     positive, the returned value is the greatest integer"
      *>   §1989:A.2.18.4 RV3 "If the value of argument-1 is
      *>     negative, the returned value is the least integer"
      *> ISO §2023:15.44.4 RV1 — FUNCTION INTEGER returns "the greatest integer less than or equal to the value of
      *> argument-1", exercised at --std 85 (the edition leg conformance:cases/15.42.3-Argument-rule/l1_integer_family_notes cannot
      *> reach: the OPTIONS paragraph's ARITHMETIC clause and FUNCTION FRACTION-PART are both post-85).
      *>
      *> WHY THIS ONE IS STILL NORMATIVE UNDER NATIVE ARITHMETIC, WHICH IS ALL COBOL-85 HAS. §2023:15.4.1 makes a
      *> returned value under native arithmetic "an implementor-defined approximation" only where the function
      *> is defined BY an equivalent arithmetic expression, and closes with "When a numeric or integer function
      *> does not have an equivalent arithmetic expression, its returned value is implementor-defined unless
      *> otherwise specified in the function definition." §2023:15.44.4 r1 has no EAE and specifies the value
      *> outright, so the I-* lines below are required at every edition and in every arithmetic mode.
      *>
      *> §2023:15.44.4 RV1 applied to each argument (all exact terminating decimals):
      *>   -1.5  -> -2   (-2 <= -1.5; -1 is not)             [§2023:15.44.4 NOTE: -1.5 returns -2]
      *>   +1.5  -> +1                                        [§2023:15.44.4 NOTE: +1.5 returns +1]
      *>    0    ->  0                                        [§2023:15.44.4 NOTE: zero returns zero]
      *>   -1.0  -> -1   (an EXACT integer — the floor does not step down to -2)
      *>   +1.0  -> +1
      *>   -0.5  -> -1   (-1 <= -0.5; 0 is not — a truncate-toward-zero body returns 0 here)
      *>   -0.25 -> -1   (same, with a magnitude a truncating body would also report as 0)
      *>
      *> §2023:15.49.4 RV1's INTEGER-PART is written alongside on the SAME arguments, because §2023:15.44.4's own closing
      *> sentence is "The INTEGER-PART function is similar but returns different values for negative numbers"
      *> — the contrast is part of what the rule says. Its EAE is
      *>   (FUNCTION SIGN(a) * FUNCTION INTEGER(FUNCTION ABS(a)))   §2023:15.81.4 RV1 a/b/c for SIGN, §2023:15.7.1 for ABS
      *>   -1.5 -> (-1)*INTEGER(1.5)=-1   +1.5 -> +1   0 -> 0   -1.0 -> -1   +1.0 -> +1
      *>   -0.5 -> (-1)*INTEGER(0.5)=(-1)*0=0          -0.25 -> (-1)*INTEGER(0.25)=0
      *> ⚠ Under COBOL-85's native arithmetic §2023:15.4.1 licenses an implementor-defined APPROXIMATION of that
      *> expression, so the P-* lines are a DETERMINATION PIN, not a bare assertion. WiseOwl COBOL's §2023:15.4.1
      *> determination for the exact family is on record in docs/CONFORMANCE.md A.1 item 92, in terms:
      *> "Sign discipline is the spec's, not the carrier's — MOD floors and REM truncates (§2023:15.64.4 /
      *> §2023:15.77.4), INTEGER floors and INTEGER-PART truncates (§2023:15.44 / §2023:15.49)". Under that determination
      *> the native approximation IS the exact §2023:15.49.4 RV1 value, which is what these seven lines measure at
      *> --std 85 (each is an integer over an exact terminating-decimal argument, so any deviation changes the
      *> integer, not its precision). The same determination is what makes the pre-existing native-arithmetic
      *> golden conformance:cases/15.7.4-Returned-value-rule/pb2_float_argument_exact_family — no OPTIONS paragraph, so native — evidence
      *> for INTEGER-PART(-3.5) = -3; item 92 names that golden as its pin. The strictly NORMATIVE pin for
      *> §2023:15.49.4 RV1 remains the STANDARD-DECIMAL golden conformance:cases/15.42.3-Argument-rule/l1_integer_family_notes, where
      *> §2023:15.4.1 (rule 1) makes equality mandatory; this file adds the 85 edition leg the row otherwise leaves
      *> unmeasured.
      *>
      *> Rendering: the receiver's leftmost symbol is the FIXED INSERTION '+', which by §2023:13.18.40.5 GR5,
      *> Table 8 prints '+' for a positive or zero value and '-' for a negative one, so the sign is asserted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1INTFLR8585.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-M15 PIC S9V99 VALUE -1.5.
       01 A-P15 PIC S9V99 VALUE +1.5.
       01 A-ZRO PIC S9V99 VALUE 0.
       01 A-M10 PIC S9V99 VALUE -1.0.
       01 A-P10 PIC S9V99 VALUE +1.0.
       01 A-M05 PIC S9V99 VALUE -0.5.
       01 A-M25 PIC S9V99 VALUE -0.25.
       01 SI    PIC +99.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE SI = FUNCTION INTEGER(A-M15)
           DISPLAY "I-M15=" SI
           COMPUTE SI = FUNCTION INTEGER(A-P15)
           DISPLAY "I-P15=" SI
           COMPUTE SI = FUNCTION INTEGER(A-ZRO)
           DISPLAY "I-ZRO=" SI
           COMPUTE SI = FUNCTION INTEGER(A-M10)
           DISPLAY "I-M10=" SI
           COMPUTE SI = FUNCTION INTEGER(A-P10)
           DISPLAY "I-P10=" SI
           COMPUTE SI = FUNCTION INTEGER(A-M05)
           DISPLAY "I-M05=" SI
           COMPUTE SI = FUNCTION INTEGER(A-M25)
           DISPLAY "I-M25=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-M15)
           DISPLAY "P-M15=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-P15)
           DISPLAY "P-P15=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-ZRO)
           DISPLAY "P-ZRO=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-M10)
           DISPLAY "P-M10=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-P10)
           DISPLAY "P-P10=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-M05)
           DISPLAY "P-M05=" SI
           COMPUTE SI = FUNCTION INTEGER-PART(A-M25)
           DISPLAY "P-M25=" SI
           EXIT PROGRAM.
       END PROGRAM L1INTFLR8585.
      *>--- test
      *> id: 1989-GR-A_2_15_1-p1
      *> rules: [1989-GR-A.2.15.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.15.1 p1 (THE INTEGER FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe integer-85: INTEGER value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PINTEGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE I = FUNCTION INTEGER(-1.5).
           IF I = -2
               DISPLAY "OK   INTEGER value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER value 1"
           END-IF.
           COMPUTE I = FUNCTION INTEGER(1.5).
           IF I = 1
               DISPLAY "OK   INTEGER value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(9.9) 7).
           IF I = 2
               DISPLAY "OK   INTEGER is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL INTEGER is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PINTEGE.
