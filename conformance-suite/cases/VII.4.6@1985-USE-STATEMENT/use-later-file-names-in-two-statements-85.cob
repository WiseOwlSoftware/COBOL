      *>--- conformance-case
      *> id: use-later-file-names-in-two-statements-85
      *> rules: [1985-SR-VII.4.6.3-3, 1985-SR-VIII.4.8.3-3,
      *>    1985-SR-IX.4.8.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: use-later-file-names-in-two-statements-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.3 SR3, §1985:VIII.4.8.3 SR3, §1985:IX.4.8.3 SR3:
      *> "The same file-name must not appear in more than one USE AFTER
      *> EXCEPTION statement within the same Procedure Division."
      *> The two statements differ in their first file-name and share
      *> the later ones: S is a sequential, R a relative and X an
      *> indexed file. Fails if only the first file-name of a USE
      *> statement is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UTWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M6UTWF1.dat".
           SELECT F2 ASSIGN TO "M6UTWF2.dat".
           SELECT S ASSIGN TO "M6UTWF3.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "M6UTWF4.dat"
               ORGANIZATION IS RELATIVE.
           SELECT X ASSIGN TO "M6UTWF5.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS X-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-R PIC X(4).
       FD  F2.
       01  F2-R PIC X(4).
       FD  S.
       01  S-R PIC X(4).
       FD  R.
       01  R-R PIC X(4).
       FD  X.
       01  X-R.
           05  X-K PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1 S R X.
       D1-P.
           CONTINUE.
       D2 SECTION.
<<         USE AFTER STANDARD ERROR PROCEDURE ON F2 S R X.
       D2-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
