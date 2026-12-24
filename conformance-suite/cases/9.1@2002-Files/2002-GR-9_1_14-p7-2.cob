      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p7-2
      *> rules: [2002-GR-9.1.14-p7, 2014-GR-9.1.14-p7]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p7 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PATHS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "PATHDAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FA ASSIGN TO "PATHDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SA.
           SELECT FB ASSIGN TO "PATHDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF
           MOVE "AAAA" TO WR
           WRITE WR
           CLOSE WF
           OPEN INPUT FA
           OPEN INPUT FB
           DISPLAY "SAME-PROGRAM " SA " " SB
           CLOSE FB
           CALL "INNER"
           CLOSE FA
           CALL "INNER"
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IA ASSIGN TO "PATHDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SI.
           SELECT IN1 ASSIGN TO "PATHDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS SN.
       DATA DIVISION.
       FILE SECTION.
       FD  IA.
       01  RIA PIC X(4).
       FD  IN1.
       01  RIN PIC X(4).
       WORKING-STORAGE SECTION.
       01  SI PIC XX.
       01  SN PIC XX.
       PROCEDURE DIVISION.
           OPEN INPUT IA
           READ IA
           DISPLAY "INNER-ALL " SI " " RIA
           CLOSE IA
           OPEN INPUT IN1
           DISPLAY "INNER-NO " SN
           IF SN = "00" CLOSE IN1 END-IF
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM PATHS.
