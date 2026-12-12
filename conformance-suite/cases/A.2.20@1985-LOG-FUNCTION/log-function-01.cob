      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_bf39_01
      *> rules: [1989-AR-A.2.20.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.20.3 AR2 - LOG with arguments that satisfy
      *> "The value of argument-1 must be greater than zero.": a
      *> data item 1, a data item 10, a fraction 0.5 and an arithmetic
      *> expression 2.5 * 4. Each is > 0, so a 1985 compiler must
      *> accept and evaluate every reference (§1989:A.2.20.4 RV1: the
      *> approximation of the logarithm to the base e). Rounded to 4
      *> places: ln 1 = 0.0000, ln 10 = 2.3026 (2.302585...),
      *> ln 0.5 = -0.6931 (-0.693147...). A compiler that refuses a
      *> legal positive argument, or that returns a wrong value or
      *> sign for a fraction, fails a line. LOG is numeric, so it is
      *> used only in an arithmetic expression (§1985:IV.4.3.8.3.3 SR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3901.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ONE  PIC 9 VALUE 1.
       01 W-TEN  PIC 99 VALUE 10.
       01 W-HALF PIC 9V9 VALUE 0.5.
       01 W-R    PIC S9V9(4).
       01 W-E    PIC -9.9999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W-R ROUNDED = FUNCTION LOG (W-ONE).
           MOVE W-R TO W-E.
           DISPLAY "LOG-1=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION LOG (W-TEN).
           MOVE W-R TO W-E.
           DISPLAY "LOG-10=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION LOG (W-HALF).
           MOVE W-R TO W-E.
           DISPLAY "LOG-HALF=" W-E.
           COMPUTE W-R ROUNDED = FUNCTION LOG (2.5 * 4).
           MOVE W-R TO W-E.
           DISPLAY "LOG-EXPR=" W-E.
           EXIT PROGRAM.
       END PROGRAM G85BF3901.
      *>--- test
      *> id: g85_f36_04
      *> rules: [1989-FMT-A.2.20.2, 1989-AR-A.2.20.3-1, 1989-RV-A.2.20.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.20.2 - the format FUNCTION LOG (argument-1).
      *> §1989:A.2.20.3 AR1 - argument-1 of class numeric: a literal,
      *> a DISPLAY item with a decimal point, a BINARY item, a
      *> PACKED-DECIMAL item and an arithmetic expression
      *> (§1989:A.2.2 AR1) are each accepted.
      *> §1989:A.2.20.4 RV1 - the natural log, rounded to four places:
      *> ln 1 = 0, ln 100 = 4.60517, ln 2.5 = 0.91629,
      *> ln 1000 = 6.90776, ln 0.5 = -0.69315, ln 10 = 2.30259.
      *> A leg fails if a numeric argument is refused or a value
      *> is not the natural logarithm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3604.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A  PIC 9V9 VALUE 2.5.
       01  B  PIC 9(4) USAGE BINARY VALUE 1000.
       01  P  PIC 9V9 USAGE PACKED-DECIMAL VALUE 0.5.
       01  R  PIC -9.9999.
       PROCEDURE DIVISION.
       P1.
           COMPUTE R ROUNDED = FUNCTION LOG (1).
           DISPLAY R.
           COMPUTE R ROUNDED = FUNCTION LOG (100).
           DISPLAY R.
           COMPUTE R ROUNDED = FUNCTION LOG (A).
           DISPLAY R.
           COMPUTE R ROUNDED = FUNCTION LOG (B).
           DISPLAY R.
           COMPUTE R ROUNDED = FUNCTION LOG (P).
           DISPLAY R.
           COMPUTE R ROUNDED = FUNCTION LOG (A * 4).
           DISPLAY R.
           EXIT PROGRAM.
       END PROGRAM G85F3604.
      *>--- test
      *> id: 1989-GR-A_2_20_1-p1
      *> rules: [1989-GR-A.2.20.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.20.1 p1 (THE LOG FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe log-85: LOG value; type numeric (arithmetic use; INTEGER(...) as integer argument is the control)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLOG.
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
           COMPUTE R ROUNDED = FUNCTION LOG(1).
           IF R = 0
               DISPLAY "OK   LOG value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG value 1"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION LOG(10).
           IF R = 2.302585
               DISPLAY "OK   LOG value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG value 2"
           END-IF.
           COMPUTE R ROUNDED = FUNCTION LOG(1) * 2 - FUNCTION LOG(1).
           IF R = 0
               DISPLAY "OK   LOG in arithmetic expression"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL LOG in arithmetic expression"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION INTEGER(FUNCTION LOG(1))
               7).
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PLOG.
