      *>--- conformance-case
      *> id: g2-start-generic-over-source-key
      *> rules: [2002-SR-14.8.37.2-6, 2014-SR-14.9.37.2-6,
      *>    SR-14.9.41.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2-start-generic-over-source-key-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR6 b) 1. Data-name-1 of the marked START
      *> statement, G1, begins at the leftmost character position of S1,
      *> the first item of the alternate record key SK. SK is defined
      *> with the SOURCE phrase, so the rule excludes it, and G1 begins
      *> at the leftmost character position of no other key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRCG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G2SRCG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS SK SOURCE IS S1 S2
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 PK  PIC X(3).
          05 S1  PIC X(2).
          05 S2  PIC X(2).
       01 IX-GEN.
          05 FILLER PIC X(3).
          05 G1  PIC X(1).
          05 FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "A" TO G1
<<         START IXF KEY IS = G1
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.
