      *>--- conformance-case
      *> id: GR-9_3_6-2
      *> rules: [GR-9.3.6-2, GR-9.3.4-p1, GR-9.3.6-p4, GR-9.3.14.2-p1,
      *>    GR-9.3.14.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.3.6 GR2 (Objects). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. COUNTER.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9.
       PROCEDURE DIVISION RETURNING RES.
           ADD 1 TO CNT
           MOVE CNT TO RES
           GOBACK.
       END METHOD BUMP.
       END FACTORY.
       END CLASS COUNTER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS COUNTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
           INVOKE COUNTER "BUMP" RETURNING R
           MOVE R TO R-E
           DISPLAY "FACTORY " R-E
           INVOKE COUNTER "BUMP" RETURNING R
           MOVE R TO R-E
           DISPLAY "FACTORY " R-E
           STOP RUN.
       END PROGRAM MAINPROG.
