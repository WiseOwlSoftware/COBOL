      *>--- conformance-case
      *> id: e85-idx-merge-giving-random
      *> rules: [1985-SR-IX.2.4.3-1]
      *> flag: {kind: syntax, at: [85], conflict: "the ACCESS MODE clause of X and the MERGE statement that names X in its GIVING phrase"}
      *> control: e85-idx-merge-giving-random-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.3 SR1: "The ACCESS MODE IS RANDOM clause must not
      *> be specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement." The indexed file X
      *> stands in the GIVING phrase of a MERGE statement. X has the
      *> clause. The two lines marked << disagree; in the control
      *> e85-idx-merge-giving-random-control, which marks the same
      *> places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85J6F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85J6FA.DAT".
           SELECT F2 ASSIGN TO "E85J6FB.DAT".
           SELECT X ASSIGN TO "E85J6FX.DAT"
               ORGANIZATION IS INDEXED
<<             ACCESS MODE IS RANDOM
               RECORD KEY IS X-K.
           SELECT SF ASSIGN TO "E85J6FW.DAT".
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
