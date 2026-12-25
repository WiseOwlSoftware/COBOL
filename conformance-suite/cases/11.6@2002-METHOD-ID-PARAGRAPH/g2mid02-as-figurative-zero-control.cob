      *>--- conformance-case
      *> id: g2mid02-as-figurative-zero-control
      *> rules: [2002-SR-11.6.2-1, 2014-SR-11.7.2-1, SR-11.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2mid02-as-figurative-zero:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M2X01K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2M2XCK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2M2XCK.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2M2XCK "NEW" RETURNING O.
           DISPLAY "CONTROL".
           STOP RUN.
       END PROGRAM G2M2X01K.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2M2XCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALPHM AS "ALPHAZ".
       PROCEDURE DIVISION.
           DISPLAY "ALPHANUMERIC AS".
       END METHOD ALPHM.
       IDENTIFICATION DIVISION.
       METHOD-ID. NATM AS N"G2NATEXT".
       PROCEDURE DIVISION.
           DISPLAY "NATIONAL AS".
       END METHOD NATM.
       END OBJECT.
       END CLASS G2M2XCK.
