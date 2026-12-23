      *>--- conformance-case
      *> id: GR-8_6_3-p2
      *> rules: [GR-8.6.3-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.3 (Scope and life cycle of data). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-04 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:8.6.3: a working-storage record with EXTERNAL, and
      *> the items of its subordinate type declaration, are external
      *> (one copy in the run unit); a record without it is internal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D863A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PART-T TYPEDEF.
          05 PT-A PIC X(3).
       01 XR EXTERNAL.
          05 XP TYPE PART-T.
       01 IR.
          05 IP TYPE PART-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ONE" TO PT-A OF XP
           MOVE "ONE" TO PT-A OF IP
           CALL "D863B"
           DISPLAY PT-A OF XP
           DISPLAY PT-A OF IP
           STOP RUN.
       END PROGRAM D863A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D863B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PART-T TYPEDEF.
          05 PT-A PIC X(3).
       01 XR EXTERNAL.
          05 XP TYPE PART-T.
       01 IR.
          05 IP TYPE PART-T.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY PT-A OF XP
           MOVE "TWO" TO PT-A OF XP
           MOVE "TWO" TO PT-A OF IP
           GOBACK.
       END PROGRAM D863B.
