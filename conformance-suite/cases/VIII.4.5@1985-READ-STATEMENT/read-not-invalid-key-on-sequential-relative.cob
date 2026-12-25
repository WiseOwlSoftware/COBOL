      *>--- conformance-case
      *> id: read-not-invalid-key-on-sequential-relative
      *> rules: [1985-SR-VIII.4.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-not-invalid-key-on-sequential-relative-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR2: "Format 1 must be used for all files in
      *> sequential access mode." F is in sequential access mode.
      *> Format 1 has the AT END and NOT AT END phrases; the NOT INVALID
      *> KEY phrase is one of format 2. The USE procedure of F stands
      *> for the AT END phrase, so nothing else is wrong. A compiler that
      *> knows format 2 by INVALID KEY or KEY alone accepts the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17RNR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17rnr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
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
