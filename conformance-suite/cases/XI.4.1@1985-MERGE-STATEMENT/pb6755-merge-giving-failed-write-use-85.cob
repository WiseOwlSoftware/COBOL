      *>--- conformance-case
      *> id: pb6755-merge-giving-failed-write-use-85
      *> rules: [1985-GR-XI.4.1.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6755 - COBOL-85: the implicit WRITE of a MERGE GIVING file fails and a USE procedure applies.
      *> §1985:XI.4.1.4 GR11 performs the implicit functions "such that any associated USE AFTER EXCEPTION/ERROR
      *> procedures are executed": the procedure runs once per failed WRITE (the merged records AA01, AA03, BB02,
      *> BB04 repeat each prime key once, §1985:XI.4.1.4 GR4a; status 21, the sequence error of a sequentially
      *> accessed indexed file, §1985:IX.1.3.4), touching neither F3 nor its record area (GR10). It returns, the MERGE
      *> writes the remaining records (GR11b) and closes F3 (GR11c), so the program's OPEN INPUT answers 00 and F3
      *> holds AA01 and BB02. docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (e). An OPEN answering 41 (and a third
      *> USE line) means the MERGE left the file open.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6755B.tmp".
           SELECT F1 ASSIGN TO "PB6755B1.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
           SELECT F2 ASSIGN TO "PB6755B2.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK2.
           SELECT F3 ASSIGN TO "PB6755B3.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK3 FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC XX.
           05  SV PIC XX.
       FD  F1.
       01  FR1.
           05  IK PIC XX.
           05  IV PIC XX.
       FD  F2.
       01  FR2.
           05  IK2 PIC XX.
           05  IV2 PIC XX.
       FD  F3.
       01  FR3.
           05  IK3 PIC XX.
           05  IV3 PIC XX.
       WORKING-STORAGE SECTION.
       01  S3 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F3-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F3.
       F3-ERR-1.
           DISPLAY "USE S3=" S3.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AA01" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           MOVE "BB02" TO FR1. WRITE FR1 INVALID KEY DISPLAY "IK".
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "AA03" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           MOVE "BB04" TO FR2. WRITE FR2 INVALID KEY DISPLAY "IK".
           CLOSE F2.
           MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3.
           DISPLAY "MERGE S3=" S3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           MOVE SPACES TO FR3.
           PERFORM UNTIL FR3 = "ZZZZ"
               READ F3 AT END MOVE "ZZZZ" TO FR3 END-READ
               DISPLAY "F3=" FR3
           END-PERFORM.
           CLOSE F3.
           STOP RUN.
