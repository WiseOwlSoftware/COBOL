      *>--- conformance-case
      *> id: pb6771-external-relative-key-redefines-85
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> accept: [85, 2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6771. §1985:VIII.2.4.4 GR8 (the RELATIVE KEY of each associated file control entry of an external file connector must
      *> reference "that same external data item in each case"), with §1985:II.6.2.2.2 ("References to an external object from
      *> different programs using separate descriptions of the object are always to the same object") and §1985:X.4.5.4 GR2 (the
      *> descriptions agree only in each record-name and the size): RRN is positions 1-4 of RD-K, the complete external record EXT-K described again by a REDEFINES, so
      *> the two keys are one external data item (the same record, the same characters) whatever each program calls it, and the
      *> program is accepted. PB6771R8A writes records 2 and 3; PB6771R8B moves 2 to its key and reads record 2, printing
      *> B[SECOND-REC] KEY[   2]. The leg fails if the name or the REDEFINES makes the keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R8A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r8.dat"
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
           CALL "PB6771R8B".
           STOP RUN.
       END PROGRAM PB6771R8A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R8B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r8.dat"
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
       END PROGRAM PB6771R8B.
