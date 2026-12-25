      *>--- conformance-case
      *> id: start-indexed-only-not-invalid-key-85
      *> rules: [1985-SR-IX.4.7.3-3]
      *> flag: {kind: syntax, at: [85], why: "the START statement is
      *>    in the program, and declaratives are not"}
      *> control: start-without-invalid-key-indexed-85-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.7.3 SR3: "The INVALID KEY phrase must be
      *> specified if no applicable USE AFTER STANDARD EXCEPTION
      *> procedure is specified for file-name-1."
      *> The program has no declaratives, and the START statement has
      *> the NOT INVALID KEY phrase alone. Fails if either phrase passes
      *> for the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNIKI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STNIKI.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "AAAA" TO IX-KEY
<<         START F1 KEY IS = IX-KEY NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
