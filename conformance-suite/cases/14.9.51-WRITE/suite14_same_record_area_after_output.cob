      *>--- conformance-case
      *> id: suite14_same_record_area_after_output
      *> rules: [GR-14.9.51.4-4, GR-14.9.35.4-6, GR-14.9.32.4-3,
      *>    2014-GR-14.9.30.3-3, 2014-GR-14.9.47.3-2,
      *>    2014-GR-14.9.33.3-5]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> After a successful WRITE, REWRITE or RELEASE of a record of a
      *> file named in a SAME RECORD AREA clause, the record is still
      *> available as a record of the other files of the clause
      *> (§2014:14.9.30.3 GR3; §2023:14.9.51.4 GR4, 14.9.35.4 GR6 and
      *> 14.9.32.4 GR3). Every record is of five characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SRAO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s14sra1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "s14sra2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SW ASSIGN TO "s14sras.tmp".
           SELECT F3 ASSIGN TO "s14sra3.dat"
               ORGANIZATION IS SEQUENTIAL.
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2
           SAME RECORD AREA FOR SW F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(5).
       FD  F2.
       01  R2 PIC X(5).
       SD  SW.
       01  RS PIC X(5).
       FD  F3.
       01  R3 PIC X(5).
       WORKING-STORAGE SECTION.
       01  E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "HELLO" TO R1.
           WRITE R1.
           DISPLAY "WRITE " R2.
           CLOSE F1.
           OPEN I-O F1.
           READ F1 AT END MOVE "Y" TO E.
           MOVE "WORLD" TO R1.
           REWRITE R1.
           DISPLAY "REWRITE " R2.
           CLOSE F1.
           SORT SW ON ASCENDING KEY RS
               INPUT PROCEDURE IS FEED
               GIVING F2.
           OPEN INPUT F2.
           READ F2 AT END MOVE "Y" TO E.
           DISPLAY "SORTED " R2 " " E.
           CLOSE F2.
           STOP RUN.
       FEED SECTION.
       FEED-P.
           MOVE "KEY01" TO RS.
           RELEASE RS.
           DISPLAY "RELEASE " R3.
