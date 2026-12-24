      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_108-3
      *> rules: [2002-GR-14.5.12.1.5-T14.108]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 table 14: EC-SORT-MERGE-FILE-OPEN | Fatal
      *> | "A USING or GIVING file is open upon execution of a SORT
      *> or MERGE". Here the GIVING file of a SORT is open, and the
      *> USE procedure ends the run unit. The USING file of a SORT is
      *> in 2002-GR-14_5_12_1_5-T14_108, both files of a MERGE in
      *> pb5612_merge_using_open_fatal_2002 and
      *> pb5612_merge_giving_open_fatal_2002.
           >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGOPEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "sgopen1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT O1 ASSIGN TO "sgopen2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "sgopen.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1.
       01 I1-R PIC X(2).
       FD O1.
       01 O1-R PIC X(2).
       SD SW.
       01 SW-R PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       H-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "AA" TO I1-R
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT O1
           DISPLAY "BEFORE SORT"
           SORT SW ON ASCENDING KEY SW-R USING I1 GIVING O1
           DISPLAY "AFTER SORT"
           STOP RUN.
