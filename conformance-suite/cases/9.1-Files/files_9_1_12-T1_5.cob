      *>--- conformance-case
      *> id: files_9_1_12-T1_5
      *> rules: [GR-9.1.13.1-p4]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:9.1.12 (Files): an I-O status whose first digit is 5
      *> sets the record-operation exception condition. The DISPLAY
      *> lines of its .out are what that requires of this program.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECOPX3.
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
