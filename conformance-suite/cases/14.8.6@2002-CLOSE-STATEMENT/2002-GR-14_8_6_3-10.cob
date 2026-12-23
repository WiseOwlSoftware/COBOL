      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-10
      *> rules: [2002-GR-14.8.6.3-10]
      *> accept: [2002]
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR10: the result of a CLOSE of several files
      *> "is the same as if a separate CLOSE statement had been
      *> written for each file-name-1 in the same order as specified
      *> in the CLOSE statement", and when a declarative executes
      *> RESUME with the NEXT STATEMENT phrase "processing resumes at
      *> the next implicit CLOSE statement, if any." FB is not open,
      *> so the second implicit CLOSE runs its USE procedure, status
      *> 42, after FA's has given 00 and before FC's has run (FC's
      *> status is still that of its OPEN, shown as **). After the
      *> RESUME, FC is closed, which its second OPEN shows: 00, where
      *> a file still open gives 41. A compiler that leaves the
      *> statement at the first failure, or closes the files in
      *> another order, prints another line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSEM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "CLOSEMA.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SA.
           SELECT FB ASSIGN TO "CLOSEMB.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SB.
           SELECT FC ASSIGN TO "CLOSEMC.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-SC.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       FD  FC.
       01  RC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-SA PIC XX VALUE SPACES.
       01  WS-SB PIC XX VALUE SPACES.
       01  WS-SC PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DB SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       DB-P.
           DISPLAY "A " WS-SA " B " WS-SB " C " WS-SC
           RESUME AT NEXT STATEMENT.
       DC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FC.
       DC-P.
           DISPLAY "FC ERROR " WS-SC
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT FA FC
           MOVE "**" TO WS-SA WS-SB WS-SC
           CLOSE FA FB FC
           DISPLAY "A " WS-SA " B " WS-SB " C " WS-SC
           MOVE "**" TO WS-SC
           OPEN INPUT FC
           DISPLAY "FC WAS CLOSED " WS-SC
           CLOSE FC
           STOP RUN.
