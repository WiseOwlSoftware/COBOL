      *>--- conformance-case
      *> id: SR-12_3_8_3-10
      *> rules: [SR-12.3.8.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.8.3 SR10 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 W PIC 9(4).
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLEIT(N) TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINPROG.
