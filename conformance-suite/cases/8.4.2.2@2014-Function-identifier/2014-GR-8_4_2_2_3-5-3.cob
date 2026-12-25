      *>--- conformance-case
      *> id: 2014-GR-8_4_2_2_3-5-3
      *> rules: [2002-GR-8.4.2.2.3-4, 2014-GR-8.4.2.2.3-5,
      *>    GR-8.4.3.2.4-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.2.3 GR4 b): the argument of a function that has a
      *> prototype is passed BY CONTENT when it is "an object property",
      *> though its formal parameter has BY REFERENCE implied.
      *> §2014:8.4.2.2.3 GR5 and §2023:8.4.3.2.4 GR5 are the same rule.
      *> The function changes the property of the object to 99 and then
      *> returns its formal parameter. The formal parameter is a copy
      *> made before, so the function returns 7; a compiler that passes
      *> the item of the property itself returns 99.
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
       01 R-E PIC 9999/.
       PROCEDURE DIVISION.
           INVOKE CPRP "NEW" RETURNING O
           MOVE FUNCTION FNSEEP (BAL OF O O) TO R
           MOVE R TO R-E
           DISPLAY "R=" R-E
           MOVE BAL OF O TO R
           MOVE R TO R-E
           DISPLAY "BAL=" R-E
           STOP RUN.
       END PROGRAM OBJECT-PROPERTY.
