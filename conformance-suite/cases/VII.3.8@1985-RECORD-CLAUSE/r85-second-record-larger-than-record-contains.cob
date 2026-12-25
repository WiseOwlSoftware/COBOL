      *>--- conformance-case
      *> id: r85-second-record-larger-than-record-contains
      *> rules: [1985-SR-VII.3.8.3-1]
      *> flag: {kind: syntax, at: [85], conflict: "the RECORD clause,
      *>     whose integer-1 is 10, and the record description entry
      *>     SF-OVER, which has 12 character positions"}
      *> control: g85_bf22_07
      *> source-format: fixed
      *>---
      *> §1985:VII.3.8.3 SR1: "No record description entry for the file
      *> may specify a number of character positions greater than
      *> integer-1." The first entry has 10 positions and fits, the
      *> second has 12. Fails if only the first is looked at.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RSL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "A16RSL.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
<<         RECORD CONTAINS 10 CHARACTERS.
       01  SF-LONG PIC X(10).
<<     01  SF-OVER.
           02  SF-S1 PIC X(2).
           02  SF-S2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGHIJ" TO SF-LONG.
           WRITE SF-LONG.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF1".
           DISPLAY "L=" SF-LONG.
           DISPLAY "S=" SF-OVER.
           READ SF AT END DISPLAY "EOF".
           CLOSE SF.
           STOP RUN.
