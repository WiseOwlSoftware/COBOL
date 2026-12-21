      *>--- conformance-case
      *> id: GR-14_6_4-5
      *> rules: [GR-14.6.4-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.6.4 GR5 (Execution). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (checked
      *> against the 2023 text, §2023:14.6.4 GR5) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Counter.
       01 W PIC 9(3).
       01  W-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE 41 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           ADD 1 TO W
           MOVE W TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINP.
