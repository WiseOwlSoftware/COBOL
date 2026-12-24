      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_5
      *> rules: [2002-GR-9.1.12-T1.5, 2014-GR-9.1.12-T1.4]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-24, 2002-B.3-28, 2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12 Table 1 row 5 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECOP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "LCKF"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       FD  F2.
       01  R2 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS1 PIC XX.
       01  FS2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       D2-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           OPEN OUTPUT F1
           MOVE "AAAAAAAAAA" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O SHARING WITH ALL OTHER F1
           OPEN I-O SHARING WITH ALL OTHER F2
           READ F1 WITH LOCK
           READ F2 WITH LOCK
           CLOSE F2
           CLOSE F1
           STOP RUN.
