      *>--- conformance-case
      *> id: ec_data_overflow_of_a_binary_64_receiver
      *> rules: [GR-14.6.13.1.6-T13.23, 2014-GR-14.6.12.1.5-T14.19]
      *> accept: {from: 2014}
      *> requires: [A.3-17, A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-DATA-OVERFLOW | Fatal |
      *> Exponent overflow during MOVE to a receiving data item
      *> described with a standard floating-point usage". The other
      *> usage is that of strong14_ec_data_overflow_from_a_move.
      *> The largest value of FLOAT-BINARY-64 lies between 1.0E+308 and
      *> 2.0E+308 (2 to the power of 1024), so the first MOVE stores
      *> its value and the second raises the condition. The condition
      *> is fatal, so the run unit ends after its procedure.
      *> Fails if only FLOAT-BINARY-32 is checked, and the item gets
      *> infinity in silence: AFTER THE MOVE.
       >>TURN EC-DATA-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M901OVF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-64 USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-OVERFLOW.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 1.0E+308 TO F-64
           DISPLAY "1.0E+308 MOVED"
           MOVE 9.0E+308 TO F-64
           DISPLAY "AFTER THE MOVE"
           STOP RUN.
