      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-16-2-control
      *> rules: [2014-SR-12.3.7.2-16, 2002-SR-12.2.7.2-16]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_3_7_2-16-2:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. REALCK INHERITS BASE.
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
       END CLASS REALCK.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. REALIK.
       END INTERFACE REALIK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021Q3K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS REALCK
           PROPERTY CNT.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021Q3K.
