      *>--- conformance-case
      *> id: 2002-GR-9_1_3-p3-2
      *> rules: [2002-GR-9.1.3-p3, 2014-GR-9.1.3-p3, GR-9.1.3-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.3 p3 (§2014:9.1.3 p3, §2023:9.1.3 p3 the same): "For
      *> internal file connectors, one file connector is associated with
      *> each file description entry." A program and the program that it
      *> contains describe a file F each. The connector of the outer F
      *> is open when INI runs, and INI's F is not: its WRITE has the
      *> status 48, its OPEN 00, and the outer WRITE after the CALL 00.
      *> Fails if one connector serves both names. The run goes on past
      *> the critical status 48, which the implementor decides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr913p3a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OUTER OPEN " FS
           CALL "INI"
           MOVE "OUT1" TO R
           WRITE R
           DISPLAY "OUTER WRITE " FS
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "gr913p3b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS2 PIC XX.
       PROCEDURE DIVISION.
           WRITE R2
           DISPLAY "INNER WRITE UNOPENED " FS2
           OPEN OUTPUT F
           DISPLAY "INNER OPEN " FS2
           CLOSE F
           GOBACK.
       END PROGRAM INI.
       END PROGRAM OUTI.
