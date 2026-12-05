      *>--- conformance-case
      *> id: pb6755-merge-giving-failed-write-leaves-open-2002
      *> rules: [GR-14.9.24.4-12]
      *> accept: [2002, 2014, 2023]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6755 - the implicit WRITE of a MERGE GIVING file fails (the merged records carry a duplicate prime key
      *> of an indexed GIVING file written in sequence) and no USE procedure applies: "otherwise the MERGE statement is
      *> terminated" (§2002:14.8.23.3 GR12b; §2014:14.9.23.3 GR12b, §2023:14.9.24.4 GR12b), and the remaining implicit
      *> functions, the as-if CLOSE (§2002:14.8.23.3 GR12c, §2023:14.9.24.4 GR12c) among them, are not performed
      *> (docs/conformance/3/D-SORT-IMPLICIT-TRANSFERS.md (d)), so the GIVING file is still OPEN and the program's own
      *> CLOSE succeeds. COBOL-85 has no such sentence: pb6755-merge-giving-failed-write-closes-85.
      *> Each leg can fail: a CLOSE answering 42 means the MERGE closed the file, against determination (d); the SORT
      *> GIVING that follows must open the closed file again, and its records (AA01, BB02) are what the READs return.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6755B.
       ENVIRONMENT DIVISION.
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
           CLOSE F3.
           DISPLAY "MERGE-LEFT-OPEN CLOSE S3=" S3.
           SORT SW ASCENDING KEY SK USING F1 GIVING F3.
           DISPLAY "SORT-GIVING S3=" S3.
           OPEN INPUT F3.
           DISPLAY "OPEN S3=" S3.
           READ F3 AT END DISPLAY "EOF".
           DISPLAY "F3-1=" FR3.
           READ F3 AT END DISPLAY "EOF".
           DISPLAY "F3-2=" FR3.
           CLOSE F3.
           STOP RUN.
