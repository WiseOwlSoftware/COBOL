      *>--- conformance-case
      *> id: strong14_ec_data_overflow_from_a_move
      *> rules: [GR-14.6.13.1.6-T13.23, 2014-GR-14.6.12.1.5-T14.19]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-DATA-OVERFLOW | Fatal |
      *> Exponent overflow during MOVE to a receiving data item
      *> described with a standard floating-point usage". 1.0E+30 has a
      *> place in FLOAT-BINARY-32, whose greatest exponent is 38;
      *> 1.0E+300 has none. The second MOVE raises the condition; its
      *> procedure completes normally and the run unit ends there
      *> because the condition is fatal: were it nonfatal, AFTER THE
      *> MOVE would print.
       >>TURN EC-DATA-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DOV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-64 USAGE FLOAT-BINARY-64.
       01 F-32 USAGE FLOAT-BINARY-32.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-OVERFLOW.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1.0E+30 TO F-64
           MOVE F-64 TO F-32
           DISPLAY "1.0E+30 MOVED"
           MOVE 1.0E+300 TO F-64
           DISPLAY "1.0E+300 IN 64 BITS"
           MOVE F-64 TO F-32
           DISPLAY "AFTER THE MOVE"
           STOP RUN.
