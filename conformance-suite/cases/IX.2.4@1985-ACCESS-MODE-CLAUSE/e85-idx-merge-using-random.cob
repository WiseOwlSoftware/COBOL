      *>--- conformance-case
      *> id: e85-idx-merge-using-random
      *> rules: [1985-SR-IX.2.4.3-1]
      *> flag: {kind: syntax, at: [85], conflict: "the ACCESS MODE clause of X and the MERGE statement that names X in its USING phrase"}
      *> control: e85-idx-merge-using-random-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.4.3 SR1: "The ACCESS MODE IS RANDOM clause must not
      *> be specified for file-names specified in the USING or GIVING
      *> phrase of a SORT or MERGE statement." The indexed file X
      *> stands in the USING phrase of a MERGE statement. X has the
      *> clause. The two lines marked << disagree; in the control
      *> e85-idx-merge-using-random-control, which marks the same
      *> places, they agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85J5F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "E85J5FA.DAT".
           SELECT F2 ASSIGN TO "E85J5FB.DAT".
           SELECT X ASSIGN TO "E85J5FX.DAT"
               ORGANIZATION IS INDEXED
<<             ACCESS MODE IS RANDOM
               RECORD KEY IS X-K.
           SELECT SF ASSIGN TO "E85J5FW.DAT".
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
