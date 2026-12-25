      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-10
      *> rules: [2002-GR-14.8.27.3-10, 2014-GR-14.9.27.3-10,
      *>    2014-GR-14.6.2.1.1-p5, 2002-GR-14.5.2.1.1-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.27.3 GR10 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.27.3 GR10: statements executed as a result of the
      *> transfer of control by an EXIT FUNCTION or EXIT METHOD inside
      *> the range of a PERFORM are not in that range. Each element runs
      *> twice: with A = 1 a PERFORM P1 whose P1 runs the EXIT (P1EXIT);
      *> with A = 2 a GO TO P1 that falls through the end of P1 into P2
      *> (P2). A PERFORM return still armed at the end of P1 would give
      *> AFTERPERF instead.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. U25F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC X(10).
       PROCEDURE DIVISION USING A RETURNING R.
       M.
           IF A = 1
               PERFORM P1
               MOVE "AFTERPERF" TO R
               EXIT FUNCTION
           END-IF.
           GO TO P1.
       P1.
           IF A = 1
               MOVE "P1EXIT" TO R
               EXIT FUNCTION
           END-IF.
           MOVE "P1FALL" TO R.
       P2.
           MOVE "P2" TO R.
           EXIT FUNCTION.
       END FUNCTION U25F.

       IDENTIFICATION DIVISION.
       CLASS-ID. U25C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC X(10).
       PROCEDURE DIVISION USING A RETURNING R.
       M.
           IF A = 1
               PERFORM P1
               MOVE "AFTERPERF" TO R
               EXIT METHOD
           END-IF.
           GO TO P1.
       P1.
           IF A = 1
               MOVE "P1EXIT" TO R
               EXIT METHOD
           END-IF.
           MOVE "P1FALL" TO R.
       P2.
           MOVE "P2" TO R.
           EXIT METHOD.
       END METHOD RUNIT.
       END OBJECT.
       END CLASS U25C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. U25PEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION U25F
           CLASS U25C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       01 N PIC 9 VALUE 1.
       01 O USAGE OBJECT REFERENCE U25C.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION U25F(N) TO W.
           DISPLAY "F1=" W.
           MOVE 2 TO N.
           MOVE FUNCTION U25F(N) TO W.
           DISPLAY "F2=" W.
           INVOKE U25C "NEW" RETURNING O.
           MOVE 1 TO N.
           INVOKE O "RUNIT" USING N RETURNING W.
           DISPLAY "M1=" W.
           MOVE 2 TO N.
           INVOKE O "RUNIT" USING N RETURNING W.
           DISPLAY "M2=" W.
           DISPLAY "END".
           STOP RUN.
       END PROGRAM U25PEF.
