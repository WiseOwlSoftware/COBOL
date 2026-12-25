      *>--- conformance-case
      *> id: start-relative-only-not-invalid-key-85
      *> rules: [1985-SR-VIII.4.7.3-3]
      *> flag: {kind: syntax, at: [85], why: "the START statement is
      *>    in the program, and declaratives are not"}
      *> control: start-without-invalid-key-relative-85-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.7.3 SR3: "The INVALID KEY phrase must be
      *> specified if no applicable USE AFTER STANDARD EXCEPTION
      *> procedure is specified for file-name-1."
      *> The program has no declaratives, and the START statement has
      *> the NOT INVALID KEY phrase alone. Fails if either phrase passes
      *> for the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STNIKR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STNIKR.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE 1 TO RK
<<         START F1 KEY IS = RK NOT INVALID KEY DISPLAY "FOUND"
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
