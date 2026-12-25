      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-3-control
      *> rules: [2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_2-3:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. S021KK INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUMMY PIC X.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "s021g.dat".
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 G-R PIC X(4).
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021KK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M6K.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M6K.
