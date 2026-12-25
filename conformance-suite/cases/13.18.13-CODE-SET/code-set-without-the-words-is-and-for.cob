      *>--- conformance-case
      *> id: code-set-without-the-words-is-and-for
      *> rules: [2002-FMT-13.16.13.1, 2014-FMT-13.18.13.1,
      *>    FMT-13.18.13.2]
      *> accept: {from: 2002}
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2002:13.16.13.1 (§2014:13.18.13.1, §2023:13.18.13.2): the
      *> words IS and FOR of the CODE-SET clause are optional. F1 has
      *> the alphabet-name alone, F2 has ALPHANUMERIC and F3 has
      *> NATIONAL without either word.
      *> Each record is read through the alphabet it was written with,
      *> so its value comes back. A compiler that asks for one of the
      *> words refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSNOIS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS STANDARD-1
           ALPHABET NN FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "csnois1.dat".
           SELECT F2 ASSIGN TO "csnois2.dat".
           SELECT F3 ASSIGN TO "csnois3.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 CODE-SET AA.
       01  R1 PIC X(4).
       FD  F2 CODE-SET ALPHANUMERIC AA.
       01  R2 PIC X(4).
       FD  F3 CODE-SET NATIONAL NN.
       01  R3 PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2 F3
           MOVE "ABCD" TO R1
           WRITE R1
           MOVE "EFGH" TO R2
           WRITE R2
           MOVE N"IJ" TO R3
           WRITE R3
           CLOSE F1 F2 F3
           OPEN INPUT F1 F2 F3
           READ F1 AT END DISPLAY "NO RECORD" END-READ
           READ F2 AT END DISPLAY "NO RECORD" END-READ
           READ F3 AT END DISPLAY "NO RECORD" END-READ
           DISPLAY R1 " " R2
           IF R3 = N"IJ"
               DISPLAY "NATIONAL IJ"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           CLOSE F1 F2 F3
           STOP RUN.
