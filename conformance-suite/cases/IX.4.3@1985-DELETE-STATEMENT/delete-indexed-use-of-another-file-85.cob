      *>--- conformance-case
      *> id: delete-indexed-use-of-another-file-85
      *> rules: [1985-SR-IX.4.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: delete-indexed-use-of-another-file-85-control
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.3.3 SR2: "The INVALID KEY phrase must be specified
      *> for a DELETE statement which references a file which is not
      *> in sequential access mode and for which an applicable USE
      *> AFTER STANDARD EXCEPTION procedure is not specified." F is in
      *> dynamic access mode, and the one USE procedure of the program
      *> is that of G, so it is not applicable to F. A compiler that
      *> takes any USE procedure as the excuse accepts the DELETE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5DELI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "X5DELIF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS F-KEY.
           SELECT G ASSIGN TO "X5DELIG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05  F-KEY PIC X(2).
           05  F-TXT PIC X(4).
       FD  G.
       01  GR PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           OPEN OUTPUT G.
           CLOSE G.
           OPEN OUTPUT F.
           MOVE "K1AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN I-O F.
           MOVE "K1" TO F-KEY.
<<         DELETE F RECORD.
           MOVE "K1" TO F-KEY.
           READ F INVALID KEY DISPLAY "DELETED".
           CLOSE F.
           STOP RUN.
