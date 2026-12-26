      *>--- conformance-case
      *> id: GR-8_4_3_2_4-7
      *> rules: [GR-8.4.3.2.4-7, 2014-GR-8.4.2.2.3-7,
      *>    2014-SR-8.4.2.2.2-6, SR-8.4.3.2.3-6, SR-8.4.3.2.3-10,
      *>    2014-SR-8.4.2.2.2-10, FMT-14.2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.4 GR7 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CHKOMIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       01 P2 PIC X.
       01 R PIC X(2).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P1
                                BY REFERENCE OPTIONAL P2
                          RETURNING R.
           MOVE SPACES TO R
           IF P1 IS OMITTED
               MOVE "O" TO R(1:1)
           ELSE
               MOVE "P" TO R(1:1)
           END-IF
           IF P2 IS OMITTED
               MOVE "O" TO R(2:1)
           ELSE
               MOVE "P" TO R(2:1)
           END-IF
           GOBACK.
       END FUNCTION CHKOMIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CHKOMIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01  FN-CHKOMIT-E1 PIC X(2).
       01  FN-CHKOMIT-E2 PIC X(2).
       01  FN-CHKOMIT-E3 PIC X(2).
       01  FN-CHKOMIT-E4 PIC X(2).
       PROCEDURE DIVISION.
           MOVE FUNCTION CHKOMIT (A A) TO FN-CHKOMIT-E1
           DISPLAY FN-CHKOMIT-E1
           MOVE FUNCTION CHKOMIT (OMITTED A) TO FN-CHKOMIT-E2
           DISPLAY FN-CHKOMIT-E2
           MOVE FUNCTION CHKOMIT (A) TO FN-CHKOMIT-E3
           DISPLAY FN-CHKOMIT-E3
           MOVE FUNCTION CHKOMIT (OMITTED) TO FN-CHKOMIT-E4
           DISPLAY FN-CHKOMIT-E4
           STOP RUN.
       END PROGRAM MAINP.
