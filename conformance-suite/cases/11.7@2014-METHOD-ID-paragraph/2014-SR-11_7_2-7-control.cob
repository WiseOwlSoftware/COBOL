      *>--- conformance-case
      *> id: 2014-SR-11_7_2-7-control
      *> rules: [2014-SR-11.7.2-7, SR-11.7.3-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_7_2-7:
      *> the same program without the violation.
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
       01 W PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       PROCEDURE DIVISION USING A.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1727MK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1727MK.
