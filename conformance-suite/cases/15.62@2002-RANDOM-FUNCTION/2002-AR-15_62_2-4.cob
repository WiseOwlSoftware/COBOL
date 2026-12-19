      *>--- conformance-case
      *> id: 2002-AR-15_62_2-4
      *> rules: [2002-AR-15.62.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.62.2 AR4 (RANDOM function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.62.2 AR4: first reference without argument-1,
      *> seed defined by implementor; 15.62.3 RV1: returned value is >=
      *> zero and < one; what the text leaves to the implementor, which
      *> this test does not show: "the seed value is defined by the
      *> implementor" leaves open which sequence, and so which values,
      *> an argumentless first reference yields; only acceptance of the
      *> form and the RV1 range are portable. FLOAT-LONG is
      *> processor-dependent (B.3 item 5); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC S9V9(9) VALUE 0.
       01 R2 PIC S9V9(9) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R1 = FUNCTION RANDOM
           IF R1 >= 0 AND R1 < 1
               DISPLAY "FIRST IN RANGE"
           ELSE
               DISPLAY "FIRST OUT OF RANGE"
           END-IF
           COMPUTE R2 = FUNCTION RANDOM
           IF R2 >= 0 AND R2 < 1
               DISPLAY "SECOND IN RANGE"
           ELSE
               DISPLAY "SECOND OUT OF RANGE"
           END-IF
           STOP RUN.
