      *>--- conformance-case
      *> id: 2014-SR-12_4_4_7_2-3-vgroup
      *> rules: [2014-SR-12.4.4.7.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.7.2 SR3: data-name-1 a variable-length group. The
      *> message, not the code, separates SR3 from SR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D73G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "D73G.dat"
               FILE STATUS IS FS-X.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-X.
           05 FS-A PIC X.
           05 FS-B PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
