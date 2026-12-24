      *>--- conformance-case
      *> id: g2opr02-property-in-repository
      *> rules: [2002-SR-8.4.2.9.2-1, 2014-SR-8.4.2.9.2-1,
      *>    SR-8.4.3.9.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2opr02-property-not-in-repository: the
      *> REPOSITORY paragraph has the property-specifier PROPERTY
      *> BAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPR02C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROPERTY BAL
           CLASS G2OPRE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE G2OPRE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE G2OPRE "NEW" RETURNING A.
           MOVE 1234 TO BAL OF A.
           INVOKE A "SHOW".
           STOP RUN.
       END PROGRAM G2OPR02C.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2OPRE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BAL PIC 9(4) PROPERTY.
       01  BAL-E PIC ZZZ9.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       SHOW-PARA.
           MOVE BAL TO BAL-E.
           DISPLAY "BAL=" BAL-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS G2OPRE.
