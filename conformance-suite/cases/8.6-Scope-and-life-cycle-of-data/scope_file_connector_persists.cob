      *>--- conformance-case
      *> id: scope_file_connector_persists
      *> rules: [GR-8.6.4-p6, GR-9.1.4-p2, GR-8.6.4-p2, GR-8.6.4-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.6.4: a file connector of a program that is not initial
      *> keeps its open mode between activations; CANCEL ends that, and
      *> an initial program starts it closed.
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
           OPEN OUTPUT G
           DISPLAY "INIT " FS
           GOBACK.
       END PROGRAM INITPX3.
