      *>--- conformance-case
      *> id: 2014-DOC-A_1-82
      *> rules: [2014-DOC-A.1-82]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.2.3 GR6 c): "If the function is located but the
      *> resources necessary to execute the function are not available, the
      *> EC-PROGRAM-RESOURCES exception condition is set to exist"; which
      *> resources are checked is the implementor's. The determination (A.1
      *> item 89 of 2023, shared by 2014-DOC-A.1-82): the stack the
      *> activation needs. The function activates itself without end; the
      *> activation that has no stack left sets the condition, and the
      *> declarative of the activating instance names it. A compiler that did
      *> not check the stack would end the run unit with no NO-STACK line.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D14A182F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(9).
       01 R PIC 9(9).
       PROCEDURE DIVISION USING N RETURNING R.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-P.
           DISPLAY "NO-STACK=" FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           ADD 1 TO N GIVING R
           MOVE FUNCTION D14A182F(R) TO R
           GOBACK.
       END FUNCTION D14A182F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A182.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION D14A182F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(9) VALUE 0.
       01 B PIC 9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           MOVE FUNCTION D14A182F(A) TO B
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM D14A182.
