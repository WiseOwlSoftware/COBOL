      *>--- conformance-case
      *> id: write-relative-only-not-invalid-key-85
      *> rules: [1985-SR-VIII.4.9.3-3]
      *> flag: {kind: syntax, at: [85], why: "the WRITE statement is in
      *>    the program, and declaratives are not"}
      *> control: 1985-SR-VIII_4_9_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.3 SR3: "The INVALID KEY phrase must be specified
      *> if an applicable USE AFTER STANDARD EXCEPTION procedure is not
      *> specified for the associated file-name." The program has no
      *> declaratives, and the WRITE statement has the NOT INVALID KEY
      *> phrase alone. Fails if either phrase passes for the INVALID KEY
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6WNKR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M6WNKR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "K1ABC" TO F1-REC.
<<         WRITE F1-REC NOT INVALID KEY DISPLAY "WRITTEN".
           CLOSE F1.
           STOP RUN.
