      *>--- conformance-case
      *> id: r85-padding-numeric-literal-control
      *> rules: [1985-SR-VII.2.7.3-1]
      *> accept: [85]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.7.3 SR1: "Literal-1 must be a one-character
      *> nonnumeric literal." The program without the violation; the
      *> control of r85-padding-numeric-literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A4C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A4C1.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS "5".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
