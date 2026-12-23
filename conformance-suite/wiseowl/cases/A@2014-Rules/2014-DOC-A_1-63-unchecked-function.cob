      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-function
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-FUNCTION-ARG-OMITTED  (EC-PROGRAM-ARG-OMITTED at 2014) the
      *>     parameter reads as zero.
      *> EC-FUNCTION-PTR-INVALID  the pointer keeps its address (§2014:
      *>     14.9.35.3 GR14, "no data items are changed").
      *> EC-FUNCTION-NOT-FOUND  ADDRESS OF FUNCTION gives NULL.
      *> EC-FUNCTION-PTR-NULL  the run unit ends: the last DISPLAY is
      *>     not reached.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D14A163ID.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           MOVE 9 TO R
           MOVE A TO R
           GOBACK.
       END FUNCTION D14A163ID.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. D14A163IZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO R
           GOBACK.
       END FUNCTION D14A163IZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION D14A163ID
           FUNCTION D14A163IZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P FUNCTION-POINTER TO D14A163ID.
       01 Q FUNCTION-POINTER TO D14A163ID.
       01 NM PIC X(10).
       01 W PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "FN OMITTED " FUNCTION D14A163ID(OMITTED)
           SET Q TO ADDRESS OF FUNCTION D14A163ID
           SET P TO ADDRESS OF FUNCTION D14A163ID
           MOVE "D14A163IZ" TO NM
           SET P TO ADDRESS OF FUNCTION NM
           IF P = Q DISPLAY "PTR-INVALID UNCHANGED".
           MOVE "NOSUCH" TO NM
           SET P TO ADDRESS OF FUNCTION NM
           IF P = NULL DISPLAY "FN ADDRESS NULL".
           COMPUTE W = P(5)
           DISPLAY "NOT REACHED".
           STOP RUN.
