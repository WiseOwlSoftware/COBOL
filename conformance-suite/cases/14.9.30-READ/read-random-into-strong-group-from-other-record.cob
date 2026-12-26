      *>--- conformance-case
      *> id: read-random-into-strong-group-from-other-record
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-random-into-strong-group-from-other-record-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR2 (§2002:14.8.29.2 SR3, §2014:14.9.29.2
      *> SR2) stands under ALL FORMATS: "This record area, if
      *> specified, shall be a strongly-typed group item of the same
      *> type as identifier-1." The marked statement is a random READ
      *> (format 2), and the one record area is an alphanumeric item.
      *> Fails if the rule is checked for a sequential READ alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7RSR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G7RSR.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(4).
       01  W TYPE T1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO W INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W.
           CLOSE F.
           STOP RUN.
