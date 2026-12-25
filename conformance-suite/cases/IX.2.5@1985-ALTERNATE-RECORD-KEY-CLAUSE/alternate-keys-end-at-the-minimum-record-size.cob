      *>--- conformance-case
      *> id: alternate-keys-end-at-the-minimum-record-size
      *> rules: [1985-SR-IX.2.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR5: in a file of variable length records "each
      *> alternate record key must be contained within the first x
      *> character positions of the record, where x equals the minimum
      *> record size specified for the file." The RECORD clause gives
      *> 12 as the minimum. AK takes positions 5 to 8 and AU 9 to 12,
      *> so AU ends exactly at x. Each record has every character
      *> stored before its WRITE: S1 of 12 characters and L1 of 20.
      *> DERIVATION: a READ by either value of AK and of AU finds the
      *> record written with it, the short one too. No value of one key
      *> is a value of another, so a READ that uses the wrong key gives
      *> the invalid key condition.
      *> Fails if: one of the two keys within x is refused, or the
      *> short record is written without its alternate keys.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AKEYATMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "AKEYATMN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK
               ALTERNATE RECORD KEY IS AK
               ALTERNATE RECORD KEY IS AU.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 12 TO 20 CHARACTERS.
       01  S1.
           05  FK PIC X(4).
           05  AK PIC X(4).
           05  AU PIC X(4).
       01  L1.
           05  LK PIC X(12).
           05  LB PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "AAA1ALT2UNI1" TO S1.
           WRITE S1 INVALID KEY DISPLAY "WRITE 1 INVALID".
           MOVE "BBB2ALT1UNI2ABCDEFGH" TO L1.
           WRITE L1 INVALID KEY DISPLAY "WRITE 2 INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE "ALT2" TO AK.
           READ F KEY IS AK INVALID KEY DISPLAY "ALT2 INVALID".
           DISPLAY "ALT2 " S1.
           MOVE "ALT1" TO AK.
           READ F KEY IS AK INVALID KEY DISPLAY "ALT1 INVALID".
           DISPLAY "ALT1 " L1.
           MOVE "UNI1" TO AU.
           READ F KEY IS AU INVALID KEY DISPLAY "UNI1 INVALID".
           DISPLAY "UNI1 " S1.
           MOVE "UNI2" TO AU.
           READ F KEY IS AU INVALID KEY DISPLAY "UNI2 INVALID".
           DISPLAY "UNI2 " L1.
           CLOSE F.
           STOP RUN.
