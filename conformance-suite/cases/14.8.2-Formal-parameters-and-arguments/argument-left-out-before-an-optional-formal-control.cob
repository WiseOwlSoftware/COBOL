      *>--- conformance-case
      *> id: argument-left-out-before-an-optional-formal-control
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1,
      *>    SR-14.8.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of argument-left-out-before-an-optional-formal: X
      *> and Y have their arguments, and Z is omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310ARC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M1310SUB" AS NESTED USING A A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310SUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X PIC X(3).
       01  Y PIC X(3).
       01  Z PIC X(3).
       PROCEDURE DIVISION USING X Y OPTIONAL Z.
       SUB-P.
           DISPLAY X.
           IF Z IS OMITTED
               DISPLAY "Z OMITTED"
           ELSE
               DISPLAY "Z PASSED"
           END-IF.
       END PROGRAM M1310SUB.
       END PROGRAM M1310ARC.
