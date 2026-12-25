      *>--- conformance-case
      *> id: e85-idx-merge-using-random-control
      *> rules: [1985-SR-IX.2.4.3-1, 1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.3 SR1: "The ACCESS MODE IS RANDOM clause must not
      *> be specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement." The indexed file X
      *> stands in the USING phrase of a MERGE statement. X is of
      *> sequential access; the MERGE statement runs. The control of
      *> e85-idx-merge-using-random.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85J5C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85J5CA.DAT".
           SELECT F2 ASSIGN TO "E85J5CB.DAT".
           SELECT X ASSIGN TO "E85J5CX.DAT"
               ORGANIZATION IS INDEXED
<<             ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-K.
           SELECT SF ASSIGN TO "E85J5CW.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(2).
       FD  F2.
       01  R2 PIC X(2).
       FD  X.
       01  X-R.
           05 X-K PIC X.
           05 X-V PIC X.
       SD  SF.
       01  S-R.
           05 S-K PIC X.
           05 S-V PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "A1" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT X.
           MOVE "B2" TO X-R.
           WRITE X-R INVALID KEY DISPLAY "INVALID".
           CLOSE X.
<<         MERGE SF ASCENDING KEY S-K USING F1 X GIVING F2.
           OPEN INPUT F2.
           READ F2 AT END DISPLAY "EARLY END".
           DISPLAY R2.
           READ F2 AT END DISPLAY "EARLY END".
           DISPLAY R2.
           CLOSE F2.
           STOP RUN.
