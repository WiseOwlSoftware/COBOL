      *>--- conformance-case
      *> id: keys-past-a-short-description-of-fixed-length-records-85
      *> rules: [1985-SR-IX.2.5.3-5, 1985-SR-IX.2.7.3-4,
      *>    1985-SR-IX.2.5.3-2, 1985-SR-IX.2.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR5 and §1985:IX.2.7.3 SR4 bind the keys to the
      *> first x character positions "If the indexed file contains
      *> variable length records". RECORD CONTAINS 12 CHARACTERS is
      *> format 1, which "is used to specify fixed length records"
      *> (§1985:VII.3.8.4 GR3), and a record description entry may be
      *> shorter than integer-1 (§1985:VII.3.8.3 SR1 forbids a longer
      *> one only). So the prime key at positions 5 to 8 and the
      *> alternate key at 9 to 12 are legal, though R1 describes 4
      *> positions. Fails if a compiler takes the smallest record
      *> description as the minimum record size of every file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18FX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18FX.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS AK.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD CONTAINS 12 CHARACTERS.
       01  R1 PIC X(4).
       01  R2.
           05  D PIC X(4).
           05  PK PIC X(4).
           05  AK PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "DAT1KEY1ALT2" TO R2.
           WRITE R2 INVALID KEY DISPLAY "INVALID 1".
           MOVE "DAT2KEY2ALT1" TO R2.
           WRITE R2 INVALID KEY DISPLAY "INVALID 2".
           CLOSE F.
           OPEN INPUT F.
           MOVE "KEY1" TO PK.
           READ F KEY IS PK INVALID KEY DISPLAY "NO PRIME".
           DISPLAY "PRIME " R2.
           MOVE "ALT1" TO AK.
           READ F KEY IS AK INVALID KEY DISPLAY "NO ALTERNATE".
           DISPLAY "ALTERNATE " R2.
           CLOSE F.
           STOP RUN.
