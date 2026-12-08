*>--- conformance-case
*> id: pb6860-external-relative-key-occurrence-same-item-2002
*> rules: [2002-SR-12.3.4.13.2-1]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6860. §2002:5.1.3 reads the RELATIVE KEY data-name-n as "User-defined word, including qualification and
      *> subscription if needed" (§2002:12.3.4.13.2 SR1 adds only that it may be qualified), so EXT-T(2) is the table element at
      *> characters 5-8 of the external record EXT-K. PB6860N1B names those same characters RRN, with no subscript: one external
      *> data item (§1985:VIII.2.4.4 GR8), so the program is accepted: the occurrence is no part of the identity, the offset
      *> places it. N1A writes records 2 and 3, N1B reads 3 and prints B[THIRD-REC ] KEY[   3].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N1A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS EXT-T(2).
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  EXT-T PIC 9(4) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO EXT-T(2).
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO EXT-T(2).
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6860N1B".
           STOP RUN.
       END PROGRAM PB6860N1A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N1B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  FILLER PIC X(4).
           05  RRN PIC 9(4).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 3 TO RRN.
           READ EXT-REL INVALID KEY
               DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6860N1B.
