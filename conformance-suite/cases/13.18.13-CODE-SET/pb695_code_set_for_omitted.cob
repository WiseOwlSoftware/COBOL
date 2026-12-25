      *>--- conformance-case
      *> id: pb695_code_set_for_omitted
      *> rules: [FMT-13.18.13.2, 2014-FMT-13.18.13.1,
      *>    2002-FMT-13.16.13.1, 2002-FMT-13.3.4.1, 2014-FMT-13.4.4.1,
      *>    FMT-13.4.5.2]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.2 (§2014:13.18.13.1 and §2002:13.16.13.1 the
      *> same): FOR and IS are optional words of the CODE-SET clause.
      *> F1 leaves out FOR, F2 leaves out IS and names the alphabet
      *> alone, F3 leaves out both. A record written through the clause
      *> and read through it has the characters written. Fails if a
      *> form is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB695CSFOR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb695cs1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb695cs2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "pb695cs3.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET ALPHANUMERIC IS AL1.
       01  R1 PIC X(6).
       FD  F2 CODE-SET AL1.
       01  R2 PIC X(6).
       FD  F3 CODE-SET ALPHANUMERIC AL1.
       01  R3 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3
           MOVE "HELLO1" TO R1
           WRITE R1
           MOVE "HELLO2" TO R2
           WRITE R2
           MOVE "HELLO3" TO R3
           WRITE R3
           CLOSE F1 F2 F3
           OPEN INPUT F1 F2 F3
           READ F1 AT END DISPLAY "NO RECORD" END-READ
           READ F2 AT END DISPLAY "NO RECORD" END-READ
           READ F3 AT END DISPLAY "NO RECORD" END-READ
           DISPLAY R1 " " R2 " " R3
           CLOSE F1 F2 F3
           STOP RUN.
