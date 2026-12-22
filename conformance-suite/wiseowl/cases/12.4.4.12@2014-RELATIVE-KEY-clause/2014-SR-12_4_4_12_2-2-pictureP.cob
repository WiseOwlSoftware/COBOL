      *>--- conformance-case
      *> id: 2014-SR-12_4_4_12_2-2-pictureP
      *> rules: [2014-SR-12.4.4.12.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.4.12.2 SR2: data-name-1 is an item with the symbol P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D22P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d22.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(3)P.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
