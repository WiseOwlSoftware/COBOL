      *>--- conformance-case
      *> id: rewrite-with-use-of-another-file-indexed-85
      *> rules: [1985-SR-IX.4.6.3-3]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-with-use-of-another-file-indexed-85-control
      *>---
      *> §1985:IX.4.6.3 SR3:
      *> "The INVALID KEY phrase must be specified in the REWRITE
      *> statement for indexed files for which an appropriate USE AFTER
      *> STANDARD EXCEPTION procedure is not specified."
      *> The one USE procedure of the program is for G, another file. A
      *> compiler that any USE procedure satisfies accepts the marked
      *> REWRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUOFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rwuofi.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
           SELECT G ASSIGN TO "RWUOFIG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN I-O F.
           MOVE "0001" TO K.
<<         REWRITE R.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
