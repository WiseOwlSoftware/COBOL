*>--- conformance-case
*> id: pb6860-external-relative-key-occurrence-other-item-2002
*> rules: [2002-SR-12.3.4.13.2-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6860. As the same-item case, but PB6860N2B's key RRN lies at characters 1-4 of EXT-K while PB6860N2A's EXT-T(2)
      *> lies at characters 5-8: two storage places, so the RELATIVE KEY items are not the same external data item
      *> (§1985:VIII.2.4.4 GR8) and the program is refused COBOL1575 at 2002, where the subscripted key is itself legal (§2002:5.1.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N2A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n2.dat"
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
           CLOSE EXT-REL.
           CALL "PB6860N2B".
           STOP RUN.
       END PROGRAM PB6860N2A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6860N2B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6860n2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  RRN PIC 9(4).
           05  FILLER PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
               DISPLAY "NOREC".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6860N2B.
