      *>--- conformance-case
      *> id: g2-start-generic-over-source-key-control
      *> rules: [2002-SR-14.8.37.2-6, 2014-SR-14.9.37.2-6,
      *>    SR-14.9.41.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> requires: [A.3-23]
      *>---
      *> Control of g2-start-generic-over-source-key: the alternate
      *> record key is defined without the SOURCE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SRCG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "G2SRCG.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PK
               ALTERNATE RECORD KEY IS S1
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
           START IXF KEY IS = G1
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.
