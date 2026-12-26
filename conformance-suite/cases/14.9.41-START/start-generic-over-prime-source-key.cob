      *>--- conformance-case
      *> id: start-generic-over-prime-source-key
      *> rules: [2002-SR-14.8.37.2-6, 2014-SR-14.9.37.2-6,
      *>    SR-14.9.41.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: start-generic-over-prime-source-key-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR6 b) 1. (§2014:14.9.37.2 SR6,
      *> §2002:14.8.37.2 SR6): the leftmost character position of
      *> data-name-1 corresponds to that of "a prime or alternate
      *> record key that is associated with file-name-1 and that is
      *> defined without the SOURCE phrase in the RECORD KEY clause
      *> or ALTERNATE RECORD KEY clause".
      *> G1 begins at the leftmost character position of K1, the
      *> first item of the prime record key PK. PK is defined with
      *> the SOURCE phrase in the RECORD KEY clause, and the file has
      *> no other key. A compiler that leaves out only an alternate
      *> record key with the SOURCE phrase accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STGPSK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "STGPSK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK SOURCE IS K1 K2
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
<<         START IXF KEY IS = G1
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE IXF
           STOP RUN.
