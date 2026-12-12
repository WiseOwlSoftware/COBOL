      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_l1_sin_format_value
      *> rules: [1989-AR-A.2.39.3-1]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_sin_format_value, whose
      *>   rows are the later editions' successors of the 1985
      *>   rows named in `rules`.
      *>   §1989:A.2.39.3 AR1 "Argument-1 must be class numeric."
      *> ISO §2023:15.82.2 general format and §2023:15.82.4 RV1 — SIN's shape and
      *> its returned value, including the CODOMAIN half of the rule
      *> Format: "<u>FUNCTION</u> <u>SIN</u> ( argument-1 )" - both
      *> words underlined (required), exactly one argument in required
      *> parentheses, nothing bracketed, so no optional part exists.
      *> No conformance golden named SIN at all before this one (the
      *> only corpus occurrences were nist/programs/IF135A.cob, a
      *> regression net that cannot close a row).
      *>
      *> THE FORMAT IS EXERCISED OVER EVERY SHAPE argument-1 ADMITS.
      *> ISO 15.3 type 10: "An arithmetic expression or a numeric data
      *> item shall be specified" - so LIT is a numeric literal, ITEM
      *> a numeric data item, EXPR an arithmetic expression and NEST a
      *> nested function-identifier. If the format were silently
      *> narrowed to a bare identifier, EXPR and NEST would fail.
      *>
      *> §2023:15.82.4 RV1: "The returned value is the approximation of the
      *> sine of argument-1 and is greater than or equal to - 1 and
      *> less than or equal to +1." The rule is a CONJUNCTION and each
      *> half is pinned separately.
      *>
      *> (a) THE APPROXIMATION. Only the exact points of the sine can
      *> be pinned as digits without borrowing the implementor's own
      *> accuracy: sin(0) = 0 exactly (LIT/ITEM/EXPR/NEST), and at
      *> the quarter-turn sin is +1 / -1 and at the sixth-turn +1/2.
      *> The quarter- and sixth-turn arguments are written as the
      *> 17-digit decimal values of pi/2 and pi/6, and the receiver
      *> ROUNDS at 6 fraction digits (ISO 14.7.4), so the expected
      *> digits are the exact mathematical values and any
      *> approximation accurate to better than 5e-7 - far coarser than
      *> anything 15.4.1's implementor-defined representation would
      *> deliver - produces them. The non-zero pins are what stop a
      *> stub that returns 0 for every argument from passing.
      *>
      *> (b) THE CODOMAIN. -1 <= value <= +1 is spec-HARD and holds
      *> for every argument, with no implementor latitude, so it is
      *> measured over a swept range rather than at chosen points:
      *> 2001 arguments from -10.00 to +10.00 in steps of 0.01 - some
      *> three full turns either side of zero, so the peaks and
      *> troughs of the sine are crossed repeatedly - and OOB counts
      *> how many returned values fell outside the closed interval.
      *> The receiver carries THREE integer digits so a violating
      *> value cannot be truncated back into range before the test
      *> sees it. PEAK re-tests the bound exactly AT the maximum.
      *>
      *> QUARTER: 15.82.4 bounds the RETURNED value, not the value a
      *> receiver stores (kb/Work PB3829: 14.9.8.4 2) stores it per
      *> 14.6.8, 14.7.4 and 14.7.5). sin at the quarter-turn rounds to
      *> exactly +1 at six places, and a store that cut a value back
      *> below a bound would print +0999999 - which is what makes this
      *> line a drift guard and not decoration.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SINFV85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-B  PIC S9(3)V9(9) SIGN LEADING SEPARATE.
       01 S-6  PIC S9V9(6) SIGN LEADING SEPARATE.
       01 W-Z  PIC S9V9(9) VALUE 0.
       01 W-Q  PIC S9V9(16) VALUE 1.5707963267948966.
       01 W-X  PIC S9V9(16) VALUE 0.5235987755982988.
       01 LOW  PIC S9 VALUE -1.
       01 HIGH PIC S9 VALUE 1.
       01 LO   PIC S9(5) VALUE -1000.
       01 IDX  PIC S9(5) VALUE 0.
       01 ARG  PIC S9(3)V9(4) VALUE 0.
       01 OOB  PIC 9(6) VALUE 0.
       01  S-6-E PIC +9.999999.
       01  OOB-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE S-B = FUNCTION SIN(0)
           IF S-B = 0
               DISPLAY "LIT=ZERO"
           ELSE
               DISPLAY "LIT=NONZERO"
           END-IF
           COMPUTE S-B = FUNCTION SIN(W-Z)
           IF S-B = 0
               DISPLAY "ITEM=ZERO"
           ELSE
               DISPLAY "ITEM=NONZERO"
           END-IF
           COMPUTE S-B = FUNCTION SIN(W-Z + 0)
           IF S-B = 0
               DISPLAY "EXPR=ZERO"
           ELSE
               DISPLAY "EXPR=NONZERO"
           END-IF
           COMPUTE S-B = FUNCTION SIN(FUNCTION SIN(0))
           IF S-B = 0
               DISPLAY "NEST=ZERO"
           ELSE
               DISPLAY "NEST=NONZERO"
           END-IF
           COMPUTE S-6 ROUNDED = FUNCTION SIN(W-Q)
           MOVE S-6 TO S-6-E
           DISPLAY "QUARTER=" S-6-E
           COMPUTE S-6 ROUNDED = FUNCTION SIN(0 - W-Q)
           MOVE S-6 TO S-6-E
           DISPLAY "NQUARTER=" S-6-E
           COMPUTE S-6 ROUNDED = FUNCTION SIN(W-X)
           MOVE S-6 TO S-6-E
           DISPLAY "SIXTH=" S-6-E
           COMPUTE S-B = FUNCTION SIN(W-Q)
           IF S-B > HIGH OR S-B < LOW
               DISPLAY "PEAK=OUT"
           ELSE
               DISPLAY "PEAK=IN"
           END-IF
           PERFORM VARYING IDX FROM LO BY 1 UNTIL IDX > 1000
               COMPUTE ARG = IDX / 100
               COMPUTE S-B = FUNCTION SIN(ARG)
               IF S-B > HIGH OR S-B < LOW
                   ADD 1 TO OOB
               END-IF
           END-PERFORM
           MOVE OOB TO OOB-E
           DISPLAY "OOB=" OOB-E
           EXIT PROGRAM.
       END PROGRAM L1SINFV85.
      *>--- test
      *> id: 1989-RV-A_2_39_1-p1
      *> rules: [1989-RV-A.2.39.1-p1, 1989-FMT-A.2.39.2]
      *> accept: [85]
      *>---
      *> Also the accepted witness of §1989:A.2.39.2, the general format
      *> FUNCTION SIN ( argument-1 ): each reference below writes that
      *> form (kb/Work PB5740).
      *> §1989:A.2.39.1 p1 (THE SIN FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21SIN.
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
           COMPUTE R = FUNCTION SIN(0).
           IF NOT (R = 0)
               DISPLAY "BAD SIN1" MOVE 1 TO E.
           COMPUTE R ROUNDED = FUNCTION SIN(1.5707963268).
           IF NOT (R = 1)
               DISPLAY "BAD SIN2" MOVE 1 TO E.
           COMPUTE R = FUNCTION SIN(0.5).
           IF NOT (R >= 0.479425 AND R < 0.479427)
               DISPLAY "BAD SIN3" MOVE 1 TO E.
           COMPUTE W = FUNCTION SIN(0) + 0.
           IF E = 0 DISPLAY "S21SIN OK" ELSE DISPLAY "S21SIN FAIL".
           EXIT PROGRAM.
       END PROGRAM S21SIN.
