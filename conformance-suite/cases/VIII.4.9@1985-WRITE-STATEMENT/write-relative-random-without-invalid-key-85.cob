      *>--- conformance-case
      *> id: write-relative-random-without-invalid-key-85
      *> rules: [1985-SR-VIII.4.9.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: write-relative-random-without-invalid-key-85-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.3 SR3: "The INVALID KEY phrase must be
      *> specified if an applicable USE AFTER STANDARD EXCEPTION
      *> procedure is not specified for the associated file-name." The
      *> rule names no access mode. The file is in the random access
      *> mode and the program has no declaratives. Fails if a compiler
      *> asks for the phrase in the sequential access mode only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18WA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18WA.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  D PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K.
           MOVE "REC1" TO D.
<<         WRITE R.
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
           READ F INVALID KEY DISPLAY "NONE".
           DISPLAY D.
           CLOSE F.
           STOP RUN.
