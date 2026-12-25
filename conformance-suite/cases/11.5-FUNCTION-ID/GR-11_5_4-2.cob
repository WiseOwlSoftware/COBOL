      *>--- conformance-case
      *> id: GR-11_5_4-2
      *> rules: [GR-11.5.4-2, 2014-GR-11.5.3-2, 2014-FMT-12.3.7.1,
      *>    GR-12.3.8.4-11, FMT-11.5.2, 2002-GR-11.4.3-2, GR-11.5.4-1,
      *>    2014-GR-11.5.3-1, 2002-GR-11.4.3-1, FMT-10.6.1,
      *>    SR-12.3.8.3-10, GR-8.3.2.2-L2.1, 2002-FMT-12.2.7.1,
      *>    GR-8.3.2.2.10-p1, 2014-GR-8.3.1.1.1.10-p1,
      *>    2002-GR-8.3.1.1.1.10-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.5.4 GR2 (FUNCTION-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.5.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBL-PROTO AS "DBLXEXT" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
       END FUNCTION DBL-PROTO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DBL-PROTO AS "DBLXEXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 21.
       01 D PIC 9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DBL-PROTO(N) TO D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT AS "DBLXEXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING X RETURNING R.
           COMPUTE R = X * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
