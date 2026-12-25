      *>--- conformance-case
      *> id: open_against_two_open_connectors
      *> rules: [GR-14.9.27.4-4, 2014-GR-14.9.26.3-2,
      *>    2002-GR-14.8.26.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4 GR4, table 19 (table 20 of 2002 and of 2014),
      *> is entered by the "Most restrictive existing sharing mode and
      *> open mode". FA is open for input with sharing with read only
      *> and FB for input with sharing with all other; FC asks for I-O
      *> with sharing with all other. The row of FC has "Unsuccessful
      *> open" in the column of FA and "Normal open" in that of FB.
      *> L1: FA was opened first, FB last. L2: FB first, FA last. Both
      *> times the more restrictive FA decides: I-O status 61, whose
      *> exception condition is not fatal. L3: FA is closed, so FB
      *> alone counts.
      *> Fails if the request is compared only with the connector
      *> opened first, or only with the one opened last.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "opntwo.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SA.
           SELECT FB ASSIGN TO "opntwo.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SB.
           SELECT FC ASSIGN TO "opntwo.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SC.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 FA-R PIC X(4).
       FD FB.
       01 FB-R PIC X(4).
       FD FC.
       01 FC-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA PIC XX VALUE "??".
       01 SB PIC XX VALUE "??".
       01 SC PIC XX VALUE "??".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FA
           MOVE "ONE" TO FA-R
           WRITE FA-R
           CLOSE FA
           OPEN INPUT SHARING WITH READ ONLY FA
           OPEN INPUT SHARING WITH ALL OTHER FB
           OPEN I-O SHARING WITH ALL OTHER FC
           DISPLAY "L1 " SA " " SB " " SC
           CLOSE FA FB
           OPEN INPUT SHARING WITH ALL OTHER FB
           OPEN INPUT SHARING WITH READ ONLY FA
           OPEN I-O SHARING WITH ALL OTHER FC
           DISPLAY "L2 " SA " " SB " " SC
           CLOSE FA
           OPEN I-O SHARING WITH ALL OTHER FC
           DISPLAY "L3 " SB " " SC
           CLOSE FB FC
           STOP RUN.
