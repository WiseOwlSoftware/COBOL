      *>--- conformance-case
      *> id: scope_file_connector_persists
      *> rules: [GR-8.6.4-p6, GR-9.1.4-p2, GR-8.6.4-p2, GR-8.6.4-p5,
      *>    GR-8.6.4-p3, 2014-GR-8.6.3-p3, 2002-GR-8.6.3-p3,
      *>    2002-GR-8.6.3-p5, 2002-GR-8.6.3-p6, 2002-GR-8.6.3-p2,
      *>    2014-GR-8.6.3-p2, 2002-GR-9.1.4-p2, 2014-GR-9.1.4-p2,
      *>    2014-GR-8.6.3-p5, 2014-GR-8.6.3-p6]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.6.4: "The initial state of a file connector is that it
      *> is not in an open mode", and its last-used state is that of
      *> the last time it was modified. The connector of a program that
      *> is not initial keeps its open mode between activations, so the
      *> second OPEN gives 41; after CANCEL it is in the initial state
      *> again and the OPEN gives 00. An initial program finds its
      *> connector in the initial state in each activation. The USE
      *> procedure ends with RESUME, so that the run unit goes on after
      *> the status 41 (§2023:14.9.33).
      *> Fails if the connector is closed between two activations,
      *> stays open after CANCEL, or stays open for the initial
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPX3.
       PROCEDURE DIVISION.
           CALL "PLAINPX3"
           CALL "PLAINPX3"
           CANCEL "PLAINPX3"
           CALL "PLAINPX3"
           CALL "INITPX3"
           CALL "INITPX3"
           STOP RUN.
       END PROGRAM MAINPX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PLAINPX3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr914p2a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "PLAIN " FS
           GOBACK.
       END PROGRAM PLAINPX3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPX3 IS INITIAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "gr914p2b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       ERR-P.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT G
           DISPLAY "INIT " FS
           GOBACK.
       END PROGRAM INITPX3.
