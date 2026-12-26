      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-12-2-control
      *> rules: [2014-SR-14.9.23.2-12, 2002-SR-14.8.23.2-12,
      *>    SR-14.9.24.3-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_23_2-12-2: the smallest record of
      *> SW has 4 characters, as that of G1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3MGRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7S3MGW.dat".
           SELECT U1 ASSIGN TO "P7S3MG1.dat".
           SELECT U2 ASSIGN TO "P7S3MG2.dat".
           SELECT G1 ASSIGN TO "P7S3MGG.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01  SW-REC.
           05  SW-K PIC 99.
           05  SW-X PIC X(4).
       FD  U1.
       01  U1-REC PIC X(6).
       FD  U2.
       01  U2-REC PIC X(4).
       FD  G1 RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  G1-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT U1 U2.
           CLOSE U1 U2.
           MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           DISPLAY "MERGED".
           STOP RUN.
