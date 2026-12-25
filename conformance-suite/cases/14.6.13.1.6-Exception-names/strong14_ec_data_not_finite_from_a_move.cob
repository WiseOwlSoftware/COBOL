      *>--- conformance-case
      *> id: strong14_ec_data_not_finite_from_a_move
      *> rules: [GR-14.6.13.1.6-T13.22, 2014-GR-14.6.12.1.5-T14.18]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-DATA-NOT-FINITE | Fatal |
      *> Attempt to use a data item described with a standard
      *> floating-point usage when its contents are either a NaN or a
      *> representation of infinity". F holds 5 for the first MOVE and
      *> infinity for the second, which raises the condition; its
      *> procedure completes normally and the run unit ends there
      *> because the condition is fatal: were it nonfatal, AFTER THE
      *> MOVE would print.
       >>TURN EC-DATA-NOT-FINITE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-BINARY-64.
       01 N PIC S9(4).
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-NOT-FINITE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 5 TO F
           MOVE F TO N
           MOVE N TO N-E
           DISPLAY "MOVED" N-E
           SET CONTENT OF F TO FLOAT-INFINITY
           MOVE F TO N
           DISPLAY "AFTER THE MOVE"
           STOP RUN.
