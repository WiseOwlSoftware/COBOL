      *>--- conformance-case
      *> id: GR-8_4_3_2_4-4
      *> rules: [GR-8.4.3.2.4-4, 2014-GR-8.4.2.2.3-4,
      *>    2014-FMT-8.4.2.2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.4 GR4 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO DOUBLER.
       01 NUM PIC 9(4) VALUE 21.
       01 RES PIC 9(4).
       01  RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION DOUBLER
           MOVE FP(NUM) TO RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           MOVE 100 TO NUM
           DISPLAY FP(NUM)
           STOP RUN.
       END PROGRAM MAINP.
