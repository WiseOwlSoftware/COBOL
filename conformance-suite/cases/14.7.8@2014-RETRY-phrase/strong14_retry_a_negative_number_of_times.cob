      *>--- conformance-case
      *> id: strong14_retry_a_negative_number_of_times
      *> rules: [2014-GR-14.7.8.2-4, 2002-GR-14.6.8.2-4]
      *> accept: [2002, 2014]
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2014:14.7.8.2 GR4a (§2002:14.6.8.2 GR4a): if "the result of
      *> the evaluation of arithmetic-expression-1 or
      *> arithmetic-expression-2 is negative or zero, the statement is
      *> unsuccessful, the appropriate value is placed in the I-O
      *> status". The conflict is F1's: it is open with sharing with no
      *> other. A compiler that counts down from the number until it is
      *> zero never ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTNG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "S14RTNG.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "S14RTNG.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       FD F2.
       01 R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 N PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       D-1-P.
           CONTINUE.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "ABCDEFGHIJ" TO R1
           WRITE R1
           CLOSE F1
           OPEN INPUT SHARING WITH NO OTHER F1
           OPEN INPUT RETRY N TIMES F2
           DISPLAY S2
           OPEN INPUT RETRY N - 1 TIMES F2
           DISPLAY S2
           CLOSE F1
           OPEN INPUT RETRY N TIMES F2
           DISPLAY S2
           CLOSE F2
           STOP RUN.
