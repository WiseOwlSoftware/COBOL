      *>--- conformance-case
      *> id: start_length_bound_is_the_associated_key
      *> rules: [2002-GR-14.8.37.3-14, 2014-GR-14.9.37.3-14,
      *>    GR-14.9.41.4-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.3 GR14 (§2014:14.9.37.3 GR14, §2023:14.9.41.4
      *> GR14): the START is unsuccessful with the I-O status 23 if
      *> the LENGTH "does not evaluate to a positive non-zero
      *> integer that is less than or equal to the length of the
      *> associated key".
      *> The prime key K has 4 characters, the alternate keys AK 8 and
      *> SK 2, and the record holds the value of each key item, so a
      *> START whose length is valid finds it. The length of the key
      *> named decides: 8 is valid for AK and 9 is not, 3 is not
      *> valid for SK, 5 is not valid for K. The lowest valid length
      *> is 1.
      *> Fails if the prime key gives the bound for every key (AK 8, SK
      *> 3), if the record does (K 5, SK 3), or if 1 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLBASK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "stlbask.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               ALTERNATE RECORD KEY IS AK
               ALTERNATE RECORD KEY IS SK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K  PIC X(4).
           05 AK PIC X(8).
           05 SK PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "ABCD" TO K
           MOVE "STUVWXYZ" TO AK
           MOVE "QR" TO SK
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE F
           OPEN INPUT F
           START F KEY IS EQUAL TO AK WITH LENGTH 8
               INVALID KEY DISPLAY "AK 8 INVALID " FS
               NOT INVALID KEY DISPLAY "AK 8 FOUND " FS
           END-START
           START F KEY IS EQUAL TO AK WITH LENGTH 9
               INVALID KEY DISPLAY "AK 9 INVALID " FS
               NOT INVALID KEY DISPLAY "AK 9 FOUND " FS
           END-START
           START F KEY IS EQUAL TO SK WITH LENGTH 2
               INVALID KEY DISPLAY "SK 2 INVALID " FS
               NOT INVALID KEY DISPLAY "SK 2 FOUND " FS
           END-START
           START F KEY IS EQUAL TO SK WITH LENGTH 3
               INVALID KEY DISPLAY "SK 3 INVALID " FS
               NOT INVALID KEY DISPLAY "SK 3 FOUND " FS
           END-START
           START F KEY IS EQUAL TO K WITH LENGTH 5
               INVALID KEY DISPLAY "K 5 INVALID " FS
               NOT INVALID KEY DISPLAY "K 5 FOUND " FS
           END-START
           MOVE "AZZZ" TO K
           START F KEY IS EQUAL TO K WITH LENGTH 1
               INVALID KEY DISPLAY "K 1 INVALID " FS
               NOT INVALID KEY DISPLAY "K 1 FOUND " FS
           END-START
           CLOSE F
           STOP RUN.
