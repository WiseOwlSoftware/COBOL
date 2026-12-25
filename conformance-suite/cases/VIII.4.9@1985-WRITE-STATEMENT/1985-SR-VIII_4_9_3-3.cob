      *>--- conformance-case
      *> id: 1985-SR-VIII_4_9_3-3
      *> rules: [1985-SR-VIII.4.9.3-3, 1985-GR-VIII.1.3.5-3]
      *> flag: {kind: syntax, at: [85], why: "the WRITE statement is in the
      *>    program, and declaratives are not"}
      *> control: 1985-SR-VIII_4_9_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.3 SR3: "The INVALID KEY phrase must be
      *> specified if an applicable USE AFTER STANDARD EXCEPTION
      *> procedure is not specified for the associated file-name." The
      *> program has no declaratives, and the WRITE statement has no
      *> INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BSF1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "FIRST" TO F1-REC.
<<         WRITE F1-REC.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
