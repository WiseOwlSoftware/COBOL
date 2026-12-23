      *>--- conformance-case
      *> id: GR-14_9_18_4-5
      *> rules: [GR-14.9.18.4-5, GR-14.9.18.1-p1, 2014-GR-14.9.17.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.18.4 GR5 (GOBACK statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(3).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           IF X > 0
               GOBACK
           END-IF
           MOVE 9999 TO R
           GOBACK.
       END FUNCTION DBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 21.
       01 Y PIC 9(4) VALUE 0.
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DBL(N) TO Y
           MOVE Y TO Y-E
           DISPLAY Y-E
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM MAINPGM.
