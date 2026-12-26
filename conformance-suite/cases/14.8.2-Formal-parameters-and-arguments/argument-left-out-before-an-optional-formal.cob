      *>--- conformance-case
      *> id: argument-left-out-before-an-optional-formal
      *> rules: [2002-SR-14.7.1-p1, 2014-SR-14.8.1-p1,
      *>    SR-14.8.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: argument-left-out-before-an-optional-formal-control
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.1 (§2014:14.8.1, §2002:14.7.1): the number of
      *> arguments equals the number of formal parameters, "with the
      *> exception of trailing formal parameters that are specified
      *> with an OPTIONAL phrase" and omitted.
      *> Of X, Y and Z only Z is OPTIONAL, so two arguments are
      *> required and the marked line has one. Fails if a compiler
      *> takes any smaller number of arguments when the last formal
      *> parameter is OPTIONAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310AR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "M1310SUB" AS NESTED USING A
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
       END PROGRAM M1310AR.
