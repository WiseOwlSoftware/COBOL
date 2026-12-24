      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-7
      *> rules: [2002-GR-14.8.23.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR7: the processing of a USING file is
      *> initiated "as if an OPEN statement with the INPUT phrase"
      *> were executed, and "These implicit functions are performed
      *> such that any applicable USE procedures are executed." I2
      *> has been closed WITH LOCK, so it cannot be opened again: the
      *> implicit OPEN is unsuccessful with I-O status 38
      *> (§2002:9.1.12) and the USE procedure of I2 is executed; it
      *> ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGLOCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "mrglock1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "mrglock2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS I2-ST.
           SELECT O1 ASSIGN TO "mrglocko.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "mrglock.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1.
       01 I1-R PIC X(2).
       FD I2.
       01 I2-R PIC X(2).
       FD O1.
       01 O1-R PIC X(2).
       SD SW.
       01 SW-R PIC X(2).
       WORKING-STORAGE SECTION.
       01 I2-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I2.
       E-2-P.
           DISPLAY "USE PROCEDURE OF I2 " I2-ST
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "AA" TO I1-R
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT I2
           MOVE "BB" TO I2-R
           WRITE I2-R
           CLOSE I2 WITH LOCK
           DISPLAY "BEFORE MERGE " I2-ST
           MERGE SW ON ASCENDING KEY SW-R USING I1 I2 GIVING O1
           DISPLAY "AFTER MERGE"
           STOP RUN.
