      *>--- conformance-case
      *> id: r85-indexed-select-not-first-control-at-2002
      *> rules: [2002-SR-12.3.4.2-1, 2014-SR-12.4.4.2-1, SR-12.4.5.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §1985:IX.2.3.3 SR1: "The SELECT clause must be specified first
      *> in the file control entry." The program without the violation;
      *> the control of r85-indexed-select-not-first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CMC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ORGANIZATION IS INDEXED
               ASSIGN TO "R85CMC1.DAT"
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
