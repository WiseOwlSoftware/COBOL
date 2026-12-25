      *>--- conformance-case
      *> id: c13r-format-clause-legal
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1,
      *>     SR-13.18.24.3-1, 2002-SR-13.16.22.2-2,
      *>     2014-SR-13.18.24.2-2, SR-13.18.24.3-2,
      *>     2002-SR-13.16.22.2-3, 2014-SR-13.18.24.2-3,
      *>     SR-13.18.24.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-35, A.4.8]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the FORMAT clause syntax rules whose
      *> violations are the flagged tests c13r-format-*: each of those is
      *> this program with one line changed. MAIN-P ends the run unit
      *> before NEVER-P, which holds the WRITE and REWRITE statements
      *> with a FROM phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RFMTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rfmt1.dat".
           SELECT G ASSIGN TO "c13rfmt2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  F-A PIC X(4).
       FD  G RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
       01  G-REC.
           05 GA PIC X(4).
           05 GB PIC X(4).
       WORKING-STORAGE SECTION.
       01  S.
           05 SA PIC X(4).
           05 SB PIC X(4).
       01  S2.
           05 S2A PIC X(4).
           05 S2B PIC X(4).
       01  S4 REDEFINES S2 PIC X(8).
       01  S6.
           05 S6A PIC X(8).
       01  S7 REDEFINES S6 PIC X(8).
       01  T2.
           05 TA PIC X(4).
           05 TB PIC X(4).
       66  TR RENAMES TA THRU TB.
       01  S8.
           05 S8A PIC X(4).
           05 S8B USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       NEVER-P.
           OPEN OUTPUT G
           WRITE G-REC FROM S
           REWRITE G-REC FROM S2
           CLOSE G.
