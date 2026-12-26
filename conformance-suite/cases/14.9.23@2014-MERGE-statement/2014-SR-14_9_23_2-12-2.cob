      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-12-2
      *> rules: [2014-SR-14.9.23.2-12, 2002-SR-14.8.23.2-12,
      *>    SR-14.9.24.3-12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_23_2-12-2-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR12 (§2014:14.9.23.2 SR12, §2002:14.8.23.2
      *> SR12): "If the GIVING phrase is specified and the file
      *> description entry for file-name-4 describes variable-length
      *> records, the file description entry for file-name-1 shall
      *> describe neither records smaller than the smallest record nor
      *> larger than the largest record described for file-name-4." SW
      *> describes records of 3 to 6 characters and G1 of 4 to 8: the
      *> largest of SW is inside the range and the smallest is below
      *> it. Fails if only the largest record of SW is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3MGR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P7S3MGW.dat".
           SELECT U1 ASSIGN TO "P7S3MG1.dat".
           SELECT U2 ASSIGN TO "P7S3MG2.dat".
           SELECT G1 ASSIGN TO "P7S3MGG.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW RECORD IS VARYING IN SIZE FROM 3 TO 6 CHARACTERS.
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
<<         MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           DISPLAY "MERGED".
           STOP RUN.
