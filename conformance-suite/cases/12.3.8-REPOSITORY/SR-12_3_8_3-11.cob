      *>--- conformance-case
      *> id: SR-12_3_8_3-11
      *> rules: [SR-12.3.8.3-11, GR-9.4-p1, GR-8.6.6-p5, SR-8.4.6.6-p1,
      *>    SR-8.4.6.7-p1, FMT-10.6.1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:12.3.8.3 SR11 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FACT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FACT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 WS-N1 PIC 9(4).
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(9).
       PROCEDURE DIVISION USING N RETURNING R.
           IF N <= 1
               MOVE 1 TO R
           ELSE
               COMPUTE WS-N1 = N - 1
               COMPUTE R = N * FUNCTION FACT(WS-N1)
           END-IF
           GOBACK.
       END FUNCTION FACT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FACT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 1.
       01 D PIC 9(9).
       01  D-E PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION FACT(A) TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE FUNCTION FACT(B) TO D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
       END PROGRAM MAINP.
