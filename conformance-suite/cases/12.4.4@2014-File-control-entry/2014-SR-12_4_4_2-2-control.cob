      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2-control
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-12_4_4_2-2:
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
           SELECT F ASSIGN TO "s021f.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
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
       PROGRAM-ID. S021M2K.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M2K.
