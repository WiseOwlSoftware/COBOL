      *>--- conformance-case
      *> id: pb7983_file_phrase_bit_literal_expressions
      *> rules: [SR-14.9.51.3-9, SR-14.9.35.3-7,
      *>     2002-SR-14.8.47.2-9, 2002-SR-14.8.33.2-7,
      *>    2014-SR-14.9.33.2-6]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7983. A bit item written by the FILE phrase of WRITE
      *> and REWRITE may be subscripted and reference-modified by
      *> arithmetic expressions of fixed-point numeric literals without
      *> exponentiation (§2002:14.8.47.2 SR9 and §2002:14.8.33.2 SR7,
      *> §2014:14.9.47.2 SR9 and §2014:14.9.33.2 SR6, §2023:14.9.51.3
      *> SR9 and §2023:14.9.35.3 SR7). The record written is V (2), and
      *> the one it is replaced by is the second byte of W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7983I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB7983I.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 RB PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4.
       01 W PIC 1(32) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL B"0" TO U W.
           MOVE B"11110000" TO V (2).
           MOVE B"11001100" TO W (9:8).
           OPEN OUTPUT F.
           WRITE FILE F FROM V (4 / 2).
           CLOSE F.
           OPEN I-O F.
           READ F.
           DISPLAY RB.
           REWRITE FILE F FROM W (18 / 2:16 / 2).
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY RB.
           CLOSE F.
           STOP RUN.
       END PROGRAM PB7983I.
