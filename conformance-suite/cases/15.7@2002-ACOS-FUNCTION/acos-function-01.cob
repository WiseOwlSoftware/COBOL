      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-acos-alphanumeric-argument
      *> rules: [2002-AR-15.7.2-1]
      *> portable: unverified
      *>---
      *> §2002:15.7.2 AR1 - "Argument-1 shall be of class numeric."
      *> A is PIC X(3): class alphanumeric (§2002:8.5.2 Table 3), not
      *> numeric, so the reference must be refused at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ACS01N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC X(3) VALUE "100".
       01  R       PIC S9(6)V99.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R = FUNCTION ACOS(A)
           STOP RUN.
      *>--- test
      *> id: g2-acos-class-numeric-shapes
      *> rules: [2002-AR-15.7.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.7.2 AR1 - "Argument-1 shall be of class numeric."
      *> §2002:15.2 AR9 - "An arithmetic expression or a numeric
      *> data item shall be specified." Each leg writes a class-
      *> numeric argument of another shape (literal, signed display
      *> item, scaled item, packed-decimal item, arithmetic
      *> expression, a PIC 9 USAGE NATIONAL item - class numeric in
      *> 2002 by §2002:8.5.2.9 GR1 and Table 3, kb/Work PB5625
      *> reading B - and the MESSAGE COUNT item of a 2002 input CD),
      *> and each must be ACCEPTED and evaluated. Expected values:
      *> §2002:15.7.3 RV1 - the approximation of the arccosine of
      *>   argument-1
      *> COMPUTEd ROUNDED into +9.9(6):
      *>   LIT ACOS(1) = +0.000000
      *>   ZERO ACOS(0) = +1.570796
      *>   ITEM ACOS(W-I) = +3.141593
      *>   SCALE ACOS(W-SC) = +1.047198
      *>   PACK ACOS(W-PK) = +2.094395
      *>   EXPR ACOS(W-SC - 0.5) = +1.570796
      *>   NAT ACOS(W-NN) = +0.000000
      *>   CD ACOS(IN-COUNT) = +1.570796
      *> A leg fails if its argument shape is refused (the class
      *> check misfiring on a legal operand) or if the value the
      *> function receives is not that shape's value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ACS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-I   PIC S9 VALUE -1.
       01  W-SC  PIC 9V9 VALUE 0.5.
       01  W-PK  PIC S9V99 USAGE PACKED-DECIMAL VALUE -0.50.
       01  W-NN  PIC S9 USAGE NATIONAL VALUE 1.
       01  R       PIC +9.9(6).
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           MESSAGE COUNT IS IN-COUNT.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE 0 TO IN-COUNT
           COMPUTE R ROUNDED =
               FUNCTION ACOS(1)
           DISPLAY "LIT=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(0)
           DISPLAY "ZERO=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(W-I)
           DISPLAY "ITEM=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(W-SC)
           DISPLAY "SCALE=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(W-PK)
           DISPLAY "PACK=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(W-SC - 0.5)
           DISPLAY "EXPR=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(W-NN)
           DISPLAY "NAT=" R
           COMPUTE R ROUNDED =
               FUNCTION ACOS(IN-COUNT)
           DISPLAY "CD=" R
           GOBACK.
       END PROGRAM G2ACS01.
      *>--- test
      *> id: g2-acos-range-both-arithmetic-modes
      *> rules: [2002-RV-15.7.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.7.3 RV1 - "The returned value is the approximation
      *> of the arccosine of argument-1 and is greater than or equal
      *> to zero and less than or equal to π." ACOS has no equivalent
      *> arithmetic expression, so in BOTH 2002 arithmetic modes its
      *> value is an implementor-defined approximation (§2002:15.3.1
      *> "does not have an equivalent arithmetic expression, its
      *> returned value is implementor-defined") still bound by RV1.
      *> The outer program runs under native arithmetic (no ARITHMETIC
      *> clause, §2002:11.8.4.2 GR3); the contained program declares
      *> ARITHMETIC IS STANDARD, which overrides for it alone
      *> (§2002:11.8.3 GR1), so the returned value is held in a
      *> standard intermediate data item (§2002:15.3.1).
      *> Every argument lies in [-1, +1] (§2002:15.7.2 AR2). Each leg
      *> prints COMPUTE ROUNDED into +9.9(6), which for any
      *> approximation within 5E-8 of the true value gives:
      *>   M1 acos(-1)   = pi          -> +3.141593
      *>   M2 acos(-0.5) = 2pi/3       -> +2.094395
      *>   M3 acos(0)    = pi/2        -> +1.570796
      *>   M4 acos(0.5)  = pi/3        -> +1.047198
      *>   M5 acos(1)    = 0           -> +0.000000
      *>   M6 acos(W-H - 1), W-H = 0.5 -> +2.094395 (expression)
      *> and IN when 0 <= ACOS(x) <= 3.14159265358979323847 (a bound
      *> 7.4E-21 above pi; the pi literal truncated at 20 places lies
      *> BELOW pi and would refuse a more precise acos(-1)). M = native,
      *> S = standard. A leg fails if a value leaves [0, pi] (a
      *> negative or a principal-value error at the -1/+1 ends), if
      *> the approximation is wrong in the sixth place, or if the
      *> standard-arithmetic program does not compute the function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ACOS01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-H     PIC 9V9 VALUE 0.5.
       01  W-NEG   PIC S9 VALUE -1.
       01  R       PIC +9.9(6).
       01  F       PIC XXX.
       PROCEDURE DIVISION.
       P-MAIN.
           COMPUTE R ROUNDED = FUNCTION ACOS(W-NEG)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(W-NEG) >= 0 AND
              FUNCTION ACOS(W-NEG) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M1=" F " " R
           COMPUTE R ROUNDED = FUNCTION ACOS(-0.5)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(-0.5) >= 0 AND
              FUNCTION ACOS(-0.5) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M2=" F " " R
           COMPUTE R ROUNDED = FUNCTION ACOS(0)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(0) >= 0 AND
              FUNCTION ACOS(0) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M3=" F " " R
           COMPUTE R ROUNDED = FUNCTION ACOS(W-H)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(W-H) >= 0 AND
              FUNCTION ACOS(W-H) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M4=" F " " R
           COMPUTE R ROUNDED = FUNCTION ACOS(1)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(1) >= 0 AND
              FUNCTION ACOS(1) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M5=" F " " R
           COMPUTE R ROUNDED = FUNCTION ACOS(W-H - 1)
           MOVE "OUT" TO F
           IF FUNCTION ACOS(W-H - 1) >= 0 AND
              FUNCTION ACOS(W-H - 1) <= 3.14159265358979323847
              MOVE "IN" TO F
           END-IF
           DISPLAY "M6=" F " " R
           CALL "G2ACOS0S"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ACOS0S.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-H     PIC 9V9 VALUE 0.5.
       01  S-NEG   PIC S9 VALUE -1.
       01  S-R     PIC +9.9(6).
       01  S-F     PIC XXX.
       PROCEDURE DIVISION.
       S-MAIN.
           COMPUTE S-R ROUNDED = FUNCTION ACOS(S-NEG)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(S-NEG) >= 0 AND
              FUNCTION ACOS(S-NEG) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S1=" S-F " " S-R
           COMPUTE S-R ROUNDED = FUNCTION ACOS(-0.5)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(-0.5) >= 0 AND
              FUNCTION ACOS(-0.5) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S2=" S-F " " S-R
           COMPUTE S-R ROUNDED = FUNCTION ACOS(0)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(0) >= 0 AND
              FUNCTION ACOS(0) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S3=" S-F " " S-R
           COMPUTE S-R ROUNDED = FUNCTION ACOS(S-H)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(S-H) >= 0 AND
              FUNCTION ACOS(S-H) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S4=" S-F " " S-R
           COMPUTE S-R ROUNDED = FUNCTION ACOS(1)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(1) >= 0 AND
              FUNCTION ACOS(1) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S5=" S-F " " S-R
           COMPUTE S-R ROUNDED = FUNCTION ACOS(S-H - 1)
           MOVE "OUT" TO S-F
           IF FUNCTION ACOS(S-H - 1) >= 0 AND
              FUNCTION ACOS(S-H - 1) <= 3.14159265358979323847
              MOVE "IN" TO S-F
           END-IF
           DISPLAY "S6=" S-F " " S-R
           GOBACK.
       END PROGRAM G2ACOS0S.
       END PROGRAM G2ACOS01.
