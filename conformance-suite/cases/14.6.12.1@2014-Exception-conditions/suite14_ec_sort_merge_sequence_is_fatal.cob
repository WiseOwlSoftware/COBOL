      *>--- conformance-case
      *> id: suite14_ec_sort_merge_sequence_is_fatal
      *> rules: [2014-GR-14.6.12.1.5-T14.123,
      *>    2002-GR-14.5.12.1.5-T14.112]
      *> accept: [2002, 2014]
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5, Table 14: "EC-SORT-MERGE-SEQUENCE | Fatal |
      *> Sequence error on MERGE USING file". IN-1 is not in the order
      *> of the key. The procedure for the condition completes
      *> normally, and the run unit ends there because the condition is
      *> fatal: were it nonfatal, AFTER THE MERGE would print.
       >>TURN EC-SORT-MERGE-SEQUENCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14MSQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-1 ASSIGN TO "S14MSQ1.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-2 ASSIGN TO "S14MSQ2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-1 ASSIGN TO "S14MSQ3.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT MW ASSIGN TO "S14MSQW".
       DATA DIVISION.
       FILE SECTION.
       FD IN-1.
       01 IN-1-R PIC 9.
       FD IN-2.
       01 IN-2-R PIC 9.
       FD OUT-1.
       01 OUT-1-R PIC 9.
       SD MW.
       01 MW-R PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT IN-1
           MOVE 2 TO IN-1-R
           WRITE IN-1-R
           MOVE 1 TO IN-1-R
           WRITE IN-1-R
           CLOSE IN-1
           OPEN OUTPUT IN-2
           MOVE 3 TO IN-2-R
           WRITE IN-2-R
           CLOSE IN-2
           DISPLAY "START"
           MERGE MW ON ASCENDING KEY MW-R
               USING IN-1 IN-2 GIVING OUT-1
           DISPLAY "AFTER THE MERGE"
           STOP RUN.
