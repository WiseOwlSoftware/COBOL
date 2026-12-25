      *>--- conformance-case
      *> id: strong14_ec_sort_merge_release_is_fatal
      *> rules: [GR-14.6.13.1.6-T13.146,
      *>    2014-GR-14.6.12.1.5-T14.121,
      *>    2002-GR-14.5.12.1.5-T14.110]
      *> accept: {from: 2002}
      *> requires: [A.3-44, A.3-46]
      *> termination: error
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.6, Table 13: "EC-SORT-MERGE-RELEASE | Fatal |
      *> RELEASE record too long or too short". The records of SW have
      *> 5 to 10 characters. The RELEASE with 7 is right. The one with
      *> 3 raises the condition; its procedure completes normally and
      *> the run unit ends there because the condition is fatal: were
      *> it nonfatal, 3 RELEASED would print.
       >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RLZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "S14RLZW".
       DATA DIVISION.
       FILE SECTION.
       SD SW
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
           DEPENDING ON LEN.
       01 SW-R.
          05 SW-K PIC 9(5).
          05 PIC X(5).
       WORKING-STORAGE SECTION.
       01 LEN PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-K
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           DISPLAY "AFTER THE SORT"
           STOP RUN.
       IN-P.
           MOVE "00001ABCDE" TO SW-R
           MOVE 7 TO LEN
           RELEASE SW-R
           DISPLAY "7 RELEASED"
           MOVE "00002ABCDE" TO SW-R
           MOVE 3 TO LEN
           RELEASE SW-R
           DISPLAY "3 RELEASED".
       OUT-P.
           RETURN SW AT END CONTINUE END-RETURN.
