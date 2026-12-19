      *>--- conformance-case
      *> id: 2002-RV-15_3_1-2
      *> rules: [2002-RV-15.3.1-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:15.3.1 RV2 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: MOD: int1 - int2*FUNCTION INTEGER(int1/int2) gives
      *> 1; REM: num1 - num2*FUNCTION INTEGER-PART(num1/num2) gives -3;
      *> SUM 12; MEAN 4; what the text leaves to the implementor, which
      *> this test does not show: RV2: 'the result of an equivalent
      *> arithmetic expression is implementor-defined if' arguments or
      *> composing expressions are implementor-defined; p5: under native
      *> arithmetic 'the value returned is an implementor-defined
      *> approximation'; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> ARITHMETIC IS STANDARD: with no ARITHMETIC clause native
      *> arithmetic is in effect (§2002:11.8.4.2 GR3), under which each
      *> value is an implementor-defined approximation (§2002:15.3.1
      *> p5); standard arithmetic makes it equal the equivalent
      *> arithmetic expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EQVEXPR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-SUM   PIC Z9.
       01 W-MOD   PIC Z.
       01 W-REM   PIC -9.
       01 W-MEAN  PIC Z.
       01 A       PIC S99 VALUE -11.
       01 B       PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-SUM = FUNCTION SUM(3 4 5)
           COMPUTE W-MOD = FUNCTION MOD(A B)
           COMPUTE W-REM = FUNCTION REM(A B)
           COMPUTE W-MEAN = FUNCTION MEAN(2 4 6)
           DISPLAY W-SUM
           DISPLAY W-MOD
           DISPLAY W-REM
           DISPLAY W-MEAN
           STOP RUN.
