      *>--- conformance-case
      *> id: 2014-SR-12_4_4_7_2-2-length
      *> rules: [2014-SR-12.4.4.7.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.7.2 SR2: data-name-1 of three character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D72L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D72L.dat"
               FILE STATUS IS FS-X.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-X PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
