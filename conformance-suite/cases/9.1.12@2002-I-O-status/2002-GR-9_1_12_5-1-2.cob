      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-1-2
      *> rules: [2002-GR-9.1.12.5-1, 2014-GR-9.1.12.5-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12.5 GR1 - status 30: a permanent error with no
      *> further information. OPEN OUTPUT of a file whose directory
      *> does not exist fails permanently and meets none of the
      *> conditions of 31, 34, 35, 37, 38 or 39, so it is 30.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOST30W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "iost30w-no-such-dir/f.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       E-PARA.
           DISPLAY "USE " ST.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "OPEN " ST
           STOP RUN.
