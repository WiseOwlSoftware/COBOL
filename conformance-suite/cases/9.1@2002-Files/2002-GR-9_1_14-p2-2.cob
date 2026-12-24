      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p2-2
      *> rules: [2002-GR-9.1.14-p2, 2014-GR-9.1.14-p2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2002-B.3-28, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2002 w1 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHOV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "SHOVDAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FA ASSIGN TO "SHOVDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SA.
           SELECT FB ASSIGN TO "SHOVDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SB.
           SELECT FC ASSIGN TO "SHOVDAT"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS SC.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       FD  FC.
       01  RC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SB PIC XX.
       01  SC PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WF
           MOVE "AAAA" TO WR
           WRITE WR
           CLOSE WF
      *> phrase ALL OTHER on FA replaces the clause's NO OTHER
           OPEN INPUT SHARING WITH ALL OTHER FA
           OPEN INPUT FB
           DISPLAY "PHRASE-ALL " SA " " SB
           CLOSE FB
           CLOSE FA
      *> no phrase: clause NO OTHER governs FA
           OPEN INPUT FA
           OPEN INPUT FB
           DISPLAY "CLAUSE-NO " SA " " SB
           CLOSE FA
      *> phrase NO OTHER on FB replaces the clause's ALL OTHER
           OPEN INPUT SHARING WITH NO OTHER FB
           OPEN INPUT FC
           DISPLAY "PHRASE-NO " SB " " SC
           CLOSE FB
      *> no phrase: clause ALL OTHER governs, FB and FC coexist
           OPEN INPUT FB
           OPEN INPUT FC
           DISPLAY "CLAUSE-ALL " SB " " SC
           CLOSE FC
           CLOSE FB
      *> the same rules from either location: phrase NO OTHER on FA
      *> refuses FB exactly as FA's clause did
           OPEN INPUT SHARING WITH NO OTHER FA
           OPEN INPUT FB
           DISPLAY "PHRASE-SAME " SA " " SB
           CLOSE FA
           STOP RUN.
