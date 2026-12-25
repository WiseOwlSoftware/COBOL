      *>--- conformance-case
      *> id: GR-14_6_4-3
      *> rules: [GR-14.6.4-3, GR-14.6.5-p2, 2014-GR-14.6.4-p1,
      *>    2014-GR-14.6.4-3, 2014-GR-14.6.5-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.6.4 GR3 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END METHOD TWICE.
       END FACTORY.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 21.
       01 W PIC 9(4).
       01  W-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE W = COUNTER :: "TWICE" (A) + 1
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINPGM.
