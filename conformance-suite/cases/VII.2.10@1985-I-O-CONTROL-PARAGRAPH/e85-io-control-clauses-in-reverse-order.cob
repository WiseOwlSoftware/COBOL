      *>--- conformance-case
      *> id: e85-io-control-clauses-in-reverse-order
      *> rules: [1985-SR-VII.2.10.3-1]
      *> accept: [85]
      *> requires: [A.3-28, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.10.3 SR1: "The order of appearance of the clauses
      *> is immaterial." The format prints RERUN, SAME and MULTIPLE
      *> FILE TAPE; the paragraph below has them in the reverse order.
      *> Fails if the RERUN clause is taken only as the first clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16IOCR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16IOC1.DAT".
           SELECT F2 ASSIGN TO "A16IOC2.DAT".
           SELECT F3 ASSIGN TO "A16IOC3.DAT".
           SELECT F4 ASSIGN TO "A16IOC4.DAT".
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 F2
           SAME RECORD AREA FOR F3 F4
           RERUN ON F1 EVERY END OF REEL OF F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F2.
           MOVE "REC2" TO R2.
           WRITE R2.
           CLOSE F2.
           OPEN INPUT F2.
           READ F2 AT END DISPLAY "EARLY END".
           DISPLAY R2.
           CLOSE F2.
           STOP RUN.
