      *>--- conformance-case
      *> id: start-operand-not-leftmost
      *> rules: [SR-14.9.41.3-6, 2014-SR-14.9.37.2-6,
      *>    2002-SR-14.8.37.2-6, 1985-SR-IX.4.7.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: start-operand-not-leftmost-control
      *> requires: [A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR6 b) 1. Data-name-1 of the marked START
      *> statement is an alphanumeric item within the record key, and it
      *> begins at the second character position of the key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTNL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "strtnl.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IX-REC.
          05 IX-KEY  PIC X(6).
          05 IX-DATA PIC X(10).
       01 IX-REC3.
          05 IX-NUM   PIC X.
          05 IX-NTAIL PIC X(4).
          05 FILLER   PIC X(11).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT IXF
           CLOSE IXF
           OPEN INPUT IXF
<<         START IXF KEY IS = IX-NTAIL
               INVALID KEY CONTINUE
           END-START
           CLOSE IXF
           DISPLAY "DONE"
           STOP RUN.
