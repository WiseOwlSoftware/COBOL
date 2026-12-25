      *>--- conformance-case
      *> id: e85-record-contains-too-few
      *> rules: [1985-GR-VII.3.8.4-15, 1985-SR-VII.3.8.3-1]
      *> flag: {kind: syntax, at: [85], why: "both sizes are written in the program"}
      *> control: e85-record-contains-too-few-control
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
      *> clause says 19. The line marked << is the violation; the
      *> control e85-record-contains-too-few-control has a legal one
      *> there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D8F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85D8F.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F
<<             RECORD CONTAINS 19 CHARACTERS.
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
           MOVE SPACES TO F-R.
           OPEN INPUT F.
           READ F AT END DISPLAY "EARLY END".
           DISPLAY F-R.
           CLOSE F.
           STOP RUN.
