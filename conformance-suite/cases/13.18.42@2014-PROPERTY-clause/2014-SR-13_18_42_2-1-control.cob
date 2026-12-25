      *>--- conformance-case
      *> id: 2014-SR-13_18_42_2-1-control
      *> rules: [2014-SR-13.18.42.2-1, 2002-SR-13.16.40.2-1,
      *>    SR-13.18.42.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_42_2-1: the same program, with no
      *> PROPERTY clause in the file section.
       IDENTIFICATION DIVISION.
       CLASS-ID. PC3K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pc3k.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R PIC 9.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 0 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PC3K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PC3KP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
       END PROGRAM PC3KP.
