      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5
      *> rules: [2002-GR-8.4.2.2.3-4, 2014-GR-8.4.2.2.3-5,
      *>    GR-8.4.3.2.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR4 b): the argument of a function that has a
      *> prototype is passed BY CONTENT when it is an "object data item",
      *> though its formal parameter has BY REFERENCE implied.
      *> §2014:8.4.2.2.3 GR5 and §2023:8.4.3.2.4 GR5 are the same rule.
      *> The method passes the object data item OD and the object. The
      *> function invokes BUMP, which adds 1 to OD, and then returns its
      *> formal parameter. The formal parameter is a copy made before, so
      *> the function returns 7 and OD is 8; a compiler that passes OD
      *> itself returns 8.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNSEE.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-O USAGE OBJECT REFERENCE.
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
       01 R-E PIC 9999/.
       01 OD-E PIC 9999/.
       PROCEDURE DIVISION.
           MOVE FUNCTION FNSEE (OD SELF) TO R
           MOVE R TO R-E
           MOVE OD TO OD-E
           DISPLAY "R=" R-E " OD=" OD-E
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
