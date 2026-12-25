      *>--- conformance-case
      *> id: 2014-GR-13_18_43_3-19-3
      *> rules: [2014-GR-13.18.43.3-19, 2002-GR-13.16.41.3-19,
      *>    GR-13.18.43.4-19]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR19 (§2014:13.18.43.3 GR19, §2002:13.16.41.3
      *> GR19): "If the number of bytes in the logical record to be
      *> written is less than integer-4 or greater than integer-5", then
      *> b) "If a RELEASE statement is being executed, the
      *> EC-SORT-MERGE-RELEASE exception condition is set to exist and
      *> the execution of the RELEASE statement is unsuccessful."
      *> The twin of 2014-GR-13_18_43_3-19-2 with the record that is too
      *> long: R4 has 4 bytes, from 3 to 5; R6 has 6. A declarative that
      *> ends with RESUME ends the SORT (§2023:14.9.40.4 GR17), so DRAIN
      *> is not shown.
      *> Fails if only the least size is tested for RELEASE.
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19BHI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "gr19bhi.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD S RECORD CONTAINS 3 TO 5 CHARACTERS.
       01 R4.
          05 K PIC 9.
          05 FILLER PIC X(3).
       01 R2 PIC X(2).
       01 R6 PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS (1:21)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT S ON ASCENDING KEY K
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN
           DISPLAY "END"
           STOP RUN.
       FEED SECTION.
       F-P.
           MOVE "1AAA" TO R4
           RELEASE R4
           DISPLAY "IN RANGE"
           MOVE "CCCCCC" TO R6
           RELEASE R6.
       DRAIN SECTION.
       DR-P.
           DISPLAY "DRAIN".
