      *>--- conformance-case
      *> id: suite23_ec_function_arg_omitted_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.43]
      *> accept: {from: 2023}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-FUNCTION-ARG-OMITTED | Fatal
      *> | Function argument is omitted". The function moves its
      *> optional parameter. The first call gives the argument; the
      *> second omits it, and the MOVE raises the condition. Its
      *> procedure completes normally and the run unit ends there
      *> because the condition is fatal: were it nonfatal, AFTER THE
      *> MOVE would print a second time.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S23FAF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC X(4).
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL X RETURNING R.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-FUNCTION-ARG-OMITTED.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       F-S SECTION.
       F-P.
           MOVE X TO R
           DISPLAY "AFTER THE MOVE"
           GOBACK.
       END FUNCTION S23FAF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23FAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S23FAF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION S23FAF (A) TO W
           DISPLAY W
           MOVE FUNCTION S23FAF (OMITTED) TO W
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM S23FAM.
