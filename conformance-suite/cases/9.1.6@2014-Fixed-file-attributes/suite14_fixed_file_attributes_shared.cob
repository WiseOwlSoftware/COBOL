      *>--- conformance-case
      *> id: suite14_fixed_file_attributes_shared
      *> rules: [2014-GR-9.1.6-p1]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *>---
      *> A physical file keeps the attributes it was created with: its
      *> organization, record size and record type, and, if the
      *> implementor says so, the ability to share it (§2014:9.1.6). The
      *> file is created by a connector that shares it, and both
      *> connectors describe it as it was created, so both OPEN
      *> statements are successful whatever the implementor says of
      *> sharing, and both read the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FFAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "s14ffat.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-1
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-2 ASSIGN TO "s14ffat.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-2
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  R-1 PIC X(5).
       FD  F-2.
       01  R-2 PIC X(5).
       WORKING-STORAGE SECTION.
       01  ST-1 PIC XX.
       01  ST-2 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-1.
           MOVE "AL001" TO R-1.
           WRITE R-1.
           CLOSE F-1.
           OPEN INPUT F-1.
           OPEN INPUT F-2.
           DISPLAY "OPEN " ST-1 " " ST-2.
           READ F-1 AT END DISPLAY "NO RECORD" END-READ.
           READ F-2 AT END DISPLAY "NO RECORD" END-READ.
           DISPLAY R-1 " " R-2.
           CLOSE F-1 F-2.
           STOP RUN.
