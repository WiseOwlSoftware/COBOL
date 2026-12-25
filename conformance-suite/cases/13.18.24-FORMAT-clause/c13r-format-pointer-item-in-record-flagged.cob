      *>--- conformance-case
      *> id: c13r-format-pointer-item-in-record-flagged
      *> rules: [2002-SR-13.16.22.2-3, 2014-SR-13.18.24.2-3,
      *>     SR-13.18.24.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-format-clause-legal
      *> requires: [A.3-35, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR3 "Data items of class index, message-tag,
      *> object, and pointer shall not be specified in a record
      *> description entry associated with a file description entry in
      *> which a FORMAT clause is specified or in the data description
      *> entry of the identifier specified in a FROM phrase"
      *> The record of a file with a FORMAT clause is a data item of
      *> class pointer, at level 1, where its USAGE clause may stand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RFM11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rfmt1.dat".
           SELECT G ASSIGN TO "c13rfmt2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS
           FORMAT CHARACTER DATA.
<<     01  F-A USAGE POINTER.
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
