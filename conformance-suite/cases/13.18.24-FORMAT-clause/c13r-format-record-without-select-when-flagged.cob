      *>--- conformance-case
      *> id: c13r-format-record-without-select-when-flagged
      *> rules: [2002-SR-13.16.22.2-1, 2014-SR-13.18.24.2-1,
      *>     SR-13.18.24.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-format-clause-legal
      *> requires: [A.3-35, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR1 "If more than one record description entry
      *> is associated with a file description entry in which the FORMAT
      *> clause is specified, each of these record description entries
      *> shall contain a SELECT WHEN clause."
      *> F has two record description entries and neither has a SELECT
      *> WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RFMT1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rfmt1.dat".
           SELECT G ASSIGN TO "c13rfmt2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
<<     01  F-A PIC X(4). 01  F-B PIC X(4).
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
