      *>--- conformance-case
      *> id: e85-record-contains-too-few-control
      *> rules: [1985-GR-VII.3.8.4-15, 1985-SR-VII.3.8.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.4 GR15: "The size of a record is determined by
      *> the sum of the number of characters in all fixed length
      *> elementary items plus the sum of the maximum number of
      *> characters in any variable length item subordinate to the
      *> record", "regardless of the types of characters used to
      *> represent the items". §1985:VII.3.8.3 SR1: no record
      *> description of the file may specify more positions than
      *> integer-1. The record has 4 (alphanumeric), 4 (numeric with a
      *> separate sign), 6 (edited) and 3 times 2 positions: 20. The
      *> clause says 20, and the record is written and read back whole.
      *> The control of e85-record-contains-too-few.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D8C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85D8C.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
               RECORD CONTAINS 20 CHARACTERS.
       01  F-R.
           05 F-A PIC X(4).
           05 F-S PIC S9(3) SIGN IS TRAILING SEPARATE.
           05 F-E PIC ZZ9.99.
           05 F-T PIC X(2) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "ABCD" TO F-A.
           MOVE -12 TO F-S.
           MOVE 7.5 TO F-E.
           MOVE "T1" TO F-T (1).
           MOVE "T2" TO F-T (2).
           MOVE "T3" TO F-T (3).
           WRITE F-R.
           CLOSE F.
           OPEN INPUT F.
           MOVE SPACES TO F-R.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
