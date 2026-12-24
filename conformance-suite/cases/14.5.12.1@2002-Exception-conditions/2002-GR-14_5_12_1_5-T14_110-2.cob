      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_110-2
      *> rules: [2002-GR-14.5.12.1.5-T14.110]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 table 14: EC-SORT-MERGE-RELEASE | Fatal |
      *> "RELEASE record too long or too short". The records of the
      *> sort file are 5 to 10 characters. The first RELEASE gives
      *> the longest, 10, the second 11, for which the condition is
      *> raised (§2002:13.16.41.3 GR14b); its USE procedure ends the
      *> run unit. The record that is too short is in
      *> 2002-GR-14_5_12_1_5-T14_110.
           >>TURN EC-SORT-MERGE-RELEASE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLONG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "rellong.srt".
       DATA DIVISION.
       FILE SECTION.
       SD SW
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS
           DEPENDING ON W-LEN.
       01 SW-R.
          05 SW-K PIC X(5).
          05 SW-D PIC X(5).
       WORKING-STORAGE SECTION.
       01 W-LEN PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-RELEASE.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SORT SW ON ASCENDING KEY SW-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           DISPLAY "AFTER SORT"
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE "ABCDEFGHIJ" TO SW-R
           MOVE 10 TO W-LEN
           RELEASE SW-R
           DISPLAY "10 RELEASED"
           MOVE "ABCDEFGHIJ" TO SW-R
           MOVE 11 TO W-LEN
           RELEASE SW-R
           DISPLAY "11 RELEASED".
       OUT-S SECTION.
       OUT-P.
           RETURN SW AT END CONTINUE END-RETURN.
