      *>--- conformance-case
      *> id: pb6682_prime_key_within_record_contains_minimum
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6682, the accepted side of pb6682_prime_key_past_record_contains_minimum.
      *> §1985:IX.2.7.3 SR4 (cite.py OK) measures the prime record key against the minimum
      *> record size specified for the file, and §1985:VII.3.8.4 GR14 (cite.py OK) makes that
      *> integer-4 of RECORD CONTAINS integer-4 TO integer-5: here 6. The key KK at positions
      *> 3 to 4 is within it, so a record of 6 characters (R1 with N = 1, written at its own
      *> size, DOC-A.1-148) and one of 14 (N = 9) each hold their key, and a READ by either key
      *> finds its record. Written KE with N = 1 and LF with N = 9, read back by key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682KW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KK.
       DATA DIVISION.
       FILE SECTION.
       FD  IX RECORD CONTAINS 6 TO 14 CHARACTERS.
       01  R1.
           05  A  PIC XX.
           05  KK PIC XX.
           05  N  PIC 9.
           05  T  PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N.
       WORKING-STORAGE SECTION.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           MOVE "AB" TO A.
           MOVE "KE" TO KK.
           MOVE 1 TO N.
           MOVE "X" TO T (1).
           WRITE R1 INVALID KEY
           DISPLAY "WRITE 1 FAILED".
           MOVE "CD" TO A.
           MOVE "LF" TO KK.
           MOVE 9 TO N.
           MOVE "Y" TO T (1).
           MOVE "Z" TO T (9).
           WRITE R1 INVALID KEY
           DISPLAY "WRITE 2 FAILED".
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "KE" TO KK.
           READ IX INVALID KEY
           DISPLAY "READ KE FAILED".
           MOVE N TO N-E
           DISPLAY "KE " A " " KK " " N-E " " T (1).
           MOVE "LF" TO KK.
           READ IX INVALID KEY
           DISPLAY "READ LF FAILED".
           MOVE N TO N-E
           DISPLAY "LF " A " " KK " " N-E " " T (1) T (9).
           CLOSE IX.
           STOP RUN.
