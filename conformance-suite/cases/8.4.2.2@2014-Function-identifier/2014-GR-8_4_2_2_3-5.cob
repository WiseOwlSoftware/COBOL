      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5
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
       FUNCTION-ID. FNSEE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CMUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-O USAGE OBJECT REFERENCE CMUT.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X L-O RETURNING L-R.
           INVOKE L-O "BUMP"
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION FNSEE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CMUT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CMUT
           FUNCTION FNSEE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO OD
           GOBACK.
       END METHOD BUMP.
       IDENTIFICATION DIVISION.
       METHOD-ID. RUNIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION FNSEE (OD SELF) TO R
           DISPLAY "R=" R " OD=" OD
           GOBACK.
       END METHOD RUNIT.
       END OBJECT.
       END CLASS CMUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MODI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CMUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CMUT.
       PROCEDURE DIVISION.
           INVOKE CMUT "NEW" RETURNING O
           INVOKE O "RUNIT"
           STOP RUN.
       END PROGRAM MODI.
