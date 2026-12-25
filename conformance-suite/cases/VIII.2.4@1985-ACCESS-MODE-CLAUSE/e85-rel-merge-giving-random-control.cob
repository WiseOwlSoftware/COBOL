      *>--- conformance-case
      *> id: e85-rel-merge-giving-random-control
      *> rules: [1985-SR-VIII.2.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> MERGE opens X, writes the two records and closes it: X is read
      *> back, and its records are A1 and B2.
      *> §1985:VIII.2.4.3 SR4: "The ACCESS MODE IS RANDOM clause must
      *> not be specified for file-names specified in the USING or
      *> GIVING phrase of a SORT or MERGE statement." The relative file
      *> X stands in the GIVING phrase of a MERGE statement. X is of
      *> sequential access; the MERGE statement runs. The control of
      *> e85-rel-merge-giving-random.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85J3C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85J3CA.DAT".
           SELECT F2 ASSIGN TO "E85J3CB.DAT".
           SELECT X ASSIGN TO "E85J3CX.DAT"
               ORGANIZATION IS RELATIVE
<<             ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS X-N.
           SELECT SF ASSIGN TO "E85J3CW.DAT".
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
       WORKING-STORAGE SECTION.
       01  X-N PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X.
       D1-P.
           DISPLAY "I-O ON X UNSUCCESSFUL".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT F1.
           MOVE "A1" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B2" TO R2.
           WRITE R2.
           CLOSE F2.
<<         MERGE SF ASCENDING KEY S-K USING F1 F2 GIVING X.
           OPEN INPUT X.
           READ X.
           DISPLAY X-R.
           READ X.
           DISPLAY X-R.
           CLOSE X.
           STOP RUN.
