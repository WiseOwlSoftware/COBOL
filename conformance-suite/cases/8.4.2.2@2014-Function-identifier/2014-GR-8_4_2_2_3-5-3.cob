      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5-3
      *> rules: [2014-GR-8.4.2.2.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.3 GR5 (Function-identifier). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CPRP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CPRP.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNSEEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPRP
           PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-O USAGE OBJECT REFERENCE CPRP.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X L-O RETURNING L-R.
           MOVE 99 TO BAL OF L-O
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FNSEEP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBJECT-PROPERTY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPRP
           FUNCTION FNSEEP
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPRP.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           INVOKE CPRP "NEW" RETURNING O
           MOVE FUNCTION FNSEEP (BAL OF O O) TO R
           DISPLAY "R=" R
           MOVE BAL OF O TO R
           DISPLAY "BAL=" R
           STOP RUN.
       END PROGRAM OBJECT-PROPERTY.
