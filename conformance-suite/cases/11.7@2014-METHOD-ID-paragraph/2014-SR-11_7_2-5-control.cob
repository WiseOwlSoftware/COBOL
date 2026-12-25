      *>--- conformance-case
      *> id: 2014-SR-11_7_2-5-control
      *> rules: [2002-SR-11.6.2-5, 2014-SR-11.7.2-5, SR-11.7.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_7_2-5: the same program without the
      *> violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1172K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           MOVE V TO BAL.
       END METHOD.
       END OBJECT.
       END CLASS K1172K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1725MK.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1725MK.
