      *>--- conformance-case
      *> id: suite23_record_minimum_of_the_descriptions
      *> rules: [GR-13.18.43.4-9, 2014-GR-13.18.43.3-9,
      *>    2002-GR-13.16.41.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR9 (§2014:13.18.43.3 GR9 and §2002:13.16.41.3
      *> GR9 the same): without integer-2 the minimum number of
      *> bytes is the least number described for a record in the file.
      *> The records of F have 6, 4 and 10 characters and the clause
      *> says only TO 10, so the minimum is 4. A WRITE of 4 characters
      *> is successful; one of 3 is not: the number is less than the
      *> minimum (GR14a), I-O status 44 (§2023:9.1.13.6).
      *> Fails if the minimum is zero or one, the size of the first
      *> record described, the size of the last, or the maximum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RMIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s23rmin.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE TO 10 CHARACTERS
           DEPENDING ON W-L.
       01  F-6  PIC X(6).
       01  F-4  PIC X(4).
       01  F-10 PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-FS PIC XX.
       01  W-L  PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "THREE CHARACTERS " W-FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "abcdefghij" TO F-10.
           MOVE 4 TO W-L.
           WRITE F-10.
           DISPLAY "FOUR CHARACTERS  " W-FS.
           MOVE "abcdefghij" TO F-10.
           MOVE 3 TO W-L.
           WRITE F-10.
           DISPLAY "THREE CHARACTERS WRITTEN " W-FS.
           CLOSE F.
           STOP RUN.
