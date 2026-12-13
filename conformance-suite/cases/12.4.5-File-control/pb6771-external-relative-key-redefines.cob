      *>--- conformance-case
      *> id: pb6771-external-relative-key-redefines
      *> rules: [GR-12.4.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6771. §2023:14.8.4.2 (the relative key items "shall refer to the same corresponding storage") with §2023:13.18.22.4 GR1: RRN is positions 1-4 of RD-K, the complete external record EXT-K described again by a REDEFINES, so
      *> the two keys are one external data item (the same record, the same characters) whatever each program calls it, and the
      *> program is accepted. PB6771R3A writes records 2 and 3; PB6771R3B moves 2 to its key and reads record 2, printing
      *> B[SECOND-REC] KEY[   2]. The leg fails if the name or the REDEFINES makes the keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R3A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6771R3B".
           STOP RUN.
       END PROGRAM PB6771R3A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  FILLER  PIC X(8).
       01  RD-K REDEFINES EXT-K.
           05  RRN PIC 9(4).
           05  FILLER  PIC X(4).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
           DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6771R3B.
