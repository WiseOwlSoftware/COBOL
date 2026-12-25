      *>--- conformance-case
      *> id: read-not-invalid-key-on-sequential-indexed
      *> rules: [1985-SR-IX.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-not-invalid-key-on-sequential-indexed-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR4: "Format 1 must be used for all files in
      *> sequential access mode." F is in sequential access mode.
      *> Format 1 has the AT END and NOT AT END phrases; the NOT INVALID
      *> KEY phrase is one of format 2. The USE procedure of F stands
      *> for the AT END phrase, so nothing else is wrong. A compiler that
      *> knows format 2 by INVALID KEY or KEY alone accepts the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17RNI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17rni.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "0001" TO R.
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F NOT INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
