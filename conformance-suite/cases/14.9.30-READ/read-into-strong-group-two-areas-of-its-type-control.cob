      *>--- conformance-case
      *> id: read-into-strong-group-two-areas-of-its-type-control
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of read-into-strong-group-two-areas-of-its-type:
      *> the file has one record area, of the type of W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3STR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3STR.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR TYPE T1.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(4).
       01  W TYPE T1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO A1 OF FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W.
           CLOSE F.
           STOP RUN.
