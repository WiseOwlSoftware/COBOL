      *>--- conformance-case
      *> id: c13r-record-below-minimum-flagged
      *> rules: [2002-SR-13.16.41.2-3, 2014-SR-13.18.43.2-3,
      *>     SR-13.18.43.3-4, 1985-SR-VII.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the RECORD
      *>     clause of the file description entry N, whose integer-2 is 5,
      *>     and the record description entry N1, which has 4 bytes"}
      *> control: c13r-record-clause-legal
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.3 SR4 "Record descriptions for the file shall
      *> describe neither records that contain a lesser number of bytes
      *> than that specified by integer-2 nor records that contain a
      *> greater number of bytes than that specified by integer-3."
      *> N1 has 4 bytes and integer-2 is 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRC02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rrc1.dat".
           SELECT G ASSIGN TO "c13rrc2.dat".
           SELECT K ASSIGN TO "c13rrc4.dat".
           SELECT M ASSIGN TO "c13rrc5.dat".
           SELECT P ASSIGN TO "c13rrc6.dat".
           SELECT N ASSIGN TO "c13rrc7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD VARYING FROM 4 TO 8 DEPENDING ON LN.
       01  F-1 PIC X(4).
       01  F-2 PIC X(8).
       FD  P.
       01  P-LN PIC 9(3).
<<     FD  N RECORD VARYING FROM 5 TO 8.
<<     01  N1 PIC X(4).
       01  N2 PIC X(8).
       FD  G RECORD CONTAINS 4 TO 8 CHARACTERS.
       01  G-1 PIC X(4).
       01  G-2 PIC X(8).
       FD  K RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS.
       01  K-1 PIC X(8).
       FD  M RECORD CONTAINS 4 TO 8 CHARACTERS.
       01  M-1 PIC X(8).
       WORKING-STORAGE SECTION.
       01  LN PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
