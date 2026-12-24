      *>--- conformance-case
      *> id: 2014-SR-11_7_2-6-control
      *> rules: [2014-SR-11.7.2-6, SR-11.7.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-11_7_2-6:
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
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           CONTINUE.
       END METHOD.
       END OBJECT.
       END CLASS K1172K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1726MK.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1726MK.
