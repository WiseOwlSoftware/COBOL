      *>--- conformance-case
      *> id: SR-8_4_3_9_3-2
      *> rules: [SR-8.4.3.9.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.9.3 SR2 (Object property). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.9.3 SR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 42 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR
           PROPERTY CNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE CTR.
       01 W PIC 9(3).
       01  W-E PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE CTR "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           MOVE W TO W-E
           DISPLAY W-E
           MOVE 7 TO CNT OF OBJ
           MOVE CNT OF OBJ TO W
           MOVE W TO W-E
           DISPLAY W-E
           STOP RUN.
       END PROGRAM MAINPROG.
