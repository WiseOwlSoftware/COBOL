      *>--- conformance-case
      *> id: prime-key-ends-at-the-minimum-record-size
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.7.3 SR4: in a file of variable length records "the
      *> prime record key must be contained within the first x
      *> character positions of the record, where x equals the minimum
      *> record size specified for the file." The RECORD clause gives
      *> 10 as the minimum and the key takes positions 6 to 10, so it
      *> ends exactly at x. Each record has every character stored
      *> before its WRITE: S1 of 10 characters and L1 of 20.
      *> DERIVATION: the keys KEY02 and KEY01 are different, so both
      *> records are written (§1985:IX.2.7.4 GR1) and a READ by either
      *> key finds its own record, the short one too.
      *> Fails if: a key that ends at x is refused, or the short record
      *> is written without its key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PKEYATMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PKEYATMN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 10 TO 20 CHARACTERS.
       01  S1.
           05  SA PIC X(5).
           05  FK PIC X(5).
       01  L1.
           05  LA PIC X(5).
           05  LK PIC X(5).
           05  LB PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "SHORTKEY02" TO S1.
           WRITE S1 INVALID KEY DISPLAY "WRITE 1 INVALID".
           MOVE "LARGEKEY01ABCDEFGHIJ" TO L1.
           WRITE L1 INVALID KEY DISPLAY "WRITE 2 INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "KEY02" TO FK.
           READ F INVALID KEY DISPLAY "READ KEY02 INVALID".
           DISPLAY "KEY02 " S1.
           MOVE "KEY01" TO FK.
           READ F INVALID KEY DISPLAY "READ KEY01 INVALID".
           DISPLAY "KEY01 " L1.
           CLOSE F.
           STOP RUN.
