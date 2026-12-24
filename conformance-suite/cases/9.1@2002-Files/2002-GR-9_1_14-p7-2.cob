      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p7-2
      *> rules: [2002-GR-9.1.14-p7, 2014-GR-9.1.14-p7]
      *> accept: [2002, 2014]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p7: "Multiple paths of access may exist in the
      *> same runtime element, contained elements, separate runtime
      *> elements within the same run unit, or runtime elements in
      *> different run units." Two paths of access are open in one
      *> runtime element, and others in a second program that the first
      *> one calls. These are subject to the sharing mode of the first:
      *> the OPEN with NO OTHER gives 61 while the first path is open
      *> and 00 after it is closed. A compiler that refuses a second
      *> path, or that does not see the paths of another program,
      *> prints another line. Paths in different run units are not
      *> shown.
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
