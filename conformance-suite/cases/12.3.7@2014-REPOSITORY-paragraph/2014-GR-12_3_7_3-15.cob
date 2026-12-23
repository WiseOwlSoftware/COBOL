      *>--- conformance-case
      *> id: 2014-GR-12_3_7_3-15
      *> rules: [2014-GR-12.3.7.3-15, 2014-SR-8.4.5.10-p1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.3 GR15 (REPOSITORY paragraph). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CTR INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021OUT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S021CTR
           PROPERTY CNT.
       PROCEDURE DIVISION.
           CALL "S021IN"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021IN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE S021CTR.
       01 W PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE S021CTR "NEW" RETURNING OBJ
           MOVE CNT OF OBJ TO W
           DISPLAY W
           GOBACK.
       END PROGRAM S021IN.
       END PROGRAM S021OUT.
