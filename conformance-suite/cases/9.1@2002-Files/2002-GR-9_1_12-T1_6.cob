      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_6
      *> rules: [2002-GR-9.1.12-T1.6, 2014-DOC-A.4.6-7,
      *>    2014-GR-9.1.12-T1.5]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.8 GR1a: OPEN of a physical file already open by
      *> another connector in sharing-with-no-other mode gives status
      *> 61; Table 1 maps first digit 6 to EC-I-O-FILE-SHARING.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6FSHARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SHRF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "SHRF"
               ORGANIZATION IS SEQUENTIAL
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
           OPEN INPUT SHARING WITH NO OTHER F1
           OPEN INPUT F2
           DISPLAY "FS2=" FS2
           CLOSE F1
           STOP RUN.
