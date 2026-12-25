      *>--- conformance-case
      *> id: record_lengths_at_the_limits_are_written
      *> rules: [2014-GR-13.18.43.3-19, 2002-GR-13.16.41.3-19,
      *>    GR-13.18.43.4-19, GR-14.6.13.1.6-T13.146,
      *>    2014-GR-14.6.12.1.5-T14.121, 2002-GR-14.5.12.1.5-T14.110]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR19 (§2014:13.18.43.3 GR19, §2002:13.16.41.3
      *> GR19): a WRITE, REWRITE or RELEASE is unsuccessful "If the
      *> number of bytes in the logical record to be written is less
      *> than integer-4 or greater than integer-5". The records have 3
      *> and 5 characters, integer-4 and integer-5 themselves: neither
      *> less nor greater, so each statement is successful and the two
      *> sorted records are returned. The checking of the conditions
      *> that an unsuccessful statement raises is on.
      *> Fails if a limit itself is refused.
       >>TURN EC-I-O-LOGIC-ERROR EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR19LIM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr19lim.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK FILE STATUS IS ST.
           SELECT S ASSIGN TO "gr19lim.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  R3 PIC X(3).
       01  R5 PIC X(5).
       SD  S RECORD CONTAINS 3 TO 5 CHARACTERS.
       01  S3.
           05  K3 PIC 9.
           05  FILLER PIC X(2).
       01  S5.
           05  FILLER PIC 9.
           05  FILLER PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       01  RK PIC 9(4).
       01  K-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR
               EC-SORT-MERGE-RELEASE.
       D-P.
           DISPLAY "CONDITION " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE 1 TO RK
           MOVE "333" TO R3
           WRITE R3
           DISPLAY "WRITE 3 " ST
           MOVE 2 TO RK
           MOVE "55555" TO R5
           WRITE R5
           DISPLAY "WRITE 5 " ST
           CLOSE F
           OPEN I-O F
           MOVE 1 TO RK
           MOVE "ccc" TO R3
           REWRITE R3
           DISPLAY "REWRITE 3 " ST
           MOVE 2 TO RK
           MOVE "eeeee" TO R5
           REWRITE R5
           DISPLAY "REWRITE 5 " ST
           CLOSE F
           SORT S ON ASCENDING KEY K3
               INPUT PROCEDURE IS FEED OUTPUT PROCEDURE IS DRAIN
           STOP RUN.
       FEED SECTION.
       F-P.
           MOVE "2BBBB" TO S5
           RELEASE S5
           MOVE "1AA" TO S3
           RELEASE S3.
       DRAIN SECTION.
       DR-P.
           PERFORM 2 TIMES
               RETURN S AT END DISPLAY "END" END-RETURN
               MOVE K3 TO K-E
               DISPLAY "RETURN " K-E
           END-PERFORM.
