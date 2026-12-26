      *>--- conformance-case
      *> id: start-generic-over-prime-source-key-control
      *> rules: [2002-SR-14.8.37.2-6, 2014-SR-14.9.37.2-6,
      *>    SR-14.9.41.3-6]
      *> accept: {from: 2002}
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> The control of start-generic-over-prime-source-key: the
      *> prime record key is K1, defined without the SOURCE phrase.
      *> G1 is its leftmost character, and the record with the key A1
      *> begins with A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGPSKC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "STGPSKC.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 K1  PIC X(2).
          05 K2  PIC X(2).
          05 D1  PIC X(3).
       01 IX-GEN.
          05 G1  PIC X(1).
          05 FILLER PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT IXF
           MOVE "A1B1ONE" TO IX-REC
           WRITE IX-REC INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "A" TO G1
           START IXF KEY IS = G1
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE IXF
           STOP RUN.
