      *>--- conformance-case
      *> id: suite14_file_collating_forms
      *> rules: [FMT-12.4.5.7.2, 2014-FMT-12.4.4.6.1,
      *>    2002-FMT-12.3.4.6.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.6.1 gives the COLLATING SEQUENCE clause two
      *> formats. Three indexed files, one for each spelling:
      *> F1, format 1: COLLATING SEQUENCE IS alphabet-name-1
      *> alphabet-name-2. F2, format 1: the FOR ALPHANUMERIC and FOR
      *> NATIONAL phrases together, with a national key. F3, format 2:
      *> SEQUENCE OF two data-names, the prime and the alternate key,
      *> without the optional words COLLATING and IS.
      *> The alphabets are STANDARD-1 and UCS-4, so the order is that
      *> of the standards they name, not the implementor's: digits,
      *> then uppercase letters, then lowercase letters.
      *> (Record-key-name-1 of format 2 is in the case
      *> record_key_name_collating_sequence.)
      *> Each file is written in the order of the tags 1, 2, 3, 4 with
      *> the keys B, a, 1, A: read by key the tags are 3 4 1 2. The
      *> alternate key of F3 is A, 1, a, B in the same order: 2 1 4 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14COLFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 IS STANDARD-1
           ALPHABET N1 FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s14colf1.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               COLLATING SEQUENCE IS A1 N1.
           SELECT F2 ASSIGN TO "s14colf2.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K2
               COLLATING SEQUENCE FOR ALPHANUMERIC IS A1
                   FOR NATIONAL IS N1.
           SELECT F3 ASSIGN TO "s14colf3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K3
               ALTERNATE RECORD KEY IS K4
               SEQUENCE OF K3 K4 A1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05  T1 PIC X.
           05  K1 PIC X.
       FD  F2.
       01  R2.
           05  T2 PIC X(2).
           05  K2 PIC N USAGE NATIONAL.
       FD  F3.
       01  R3.
           05  T3 PIC X.
           05  K3 PIC X.
           05  K4 PIC X.
       WORKING-STORAGE SECTION.
       01  TAGS PIC X(4).
       01  I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3
           MOVE "1" TO T1 T2 T3
           MOVE "B" TO K1 K3
           MOVE N"B" TO K2
           MOVE "A" TO K4
           PERFORM PUT-P
           MOVE "2" TO T1 T2 T3
           MOVE "a" TO K1 K3
           MOVE N"a" TO K2
           MOVE "1" TO K4
           PERFORM PUT-P
           MOVE "3" TO T1 T2 T3
           MOVE "1" TO K1 K3
           MOVE N"1" TO K2
           MOVE "a" TO K4
           PERFORM PUT-P
           MOVE "4" TO T1 T2 T3
           MOVE "A" TO K1 K3
           MOVE N"A" TO K2
           MOVE "B" TO K4
           PERFORM PUT-P
           CLOSE F1 F2 F3
           OPEN INPUT F1 F2 F3
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               READ F1 NEXT RECORD AT END MOVE "?" TO T1 END-READ
               MOVE T1 TO TAGS (I:1)
           END-PERFORM
           DISPLAY "F1 " TAGS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               READ F2 NEXT RECORD AT END MOVE "?" TO T2 END-READ
               MOVE T2 TO TAGS (I:1)
           END-PERFORM
           DISPLAY "F2 " TAGS
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               READ F3 NEXT RECORD AT END MOVE "?" TO T3 END-READ
               MOVE T3 TO TAGS (I:1)
           END-PERFORM
           DISPLAY "F3 " TAGS
           MOVE "1" TO K4
           START F3 KEY IS EQUAL TO K4
               INVALID KEY DISPLAY "START ?"
           END-START
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               READ F3 NEXT RECORD AT END MOVE "?" TO T3 END-READ
               MOVE T3 TO TAGS (I:1)
           END-PERFORM
           DISPLAY "K4 " TAGS
           CLOSE F1 F2 F3
           STOP RUN.
       PUT-P.
           WRITE R1 INVALID KEY DISPLAY "R1 ?" END-WRITE
           WRITE R2 INVALID KEY DISPLAY "R2 ?" END-WRITE
           WRITE R3 INVALID KEY DISPLAY "R3 ?" END-WRITE.
