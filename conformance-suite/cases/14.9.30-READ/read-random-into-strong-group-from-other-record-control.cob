      *>--- conformance-case
      *> id: read-random-into-strong-group-from-other-record-control
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> read-random-into-strong-group-from-other-record: the record
      *> area is a strongly-typed group item of the type of W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7RSR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "G7RSR.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR TYPE T1.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(4).
       01  W TYPE T1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO A1 OF FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W INVALID KEY DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W.
           CLOSE F.
           STOP RUN.
