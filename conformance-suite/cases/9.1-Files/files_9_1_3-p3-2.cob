      *>--- conformance-case
      *> id: files_9_1_3-p3-2
      *> rules: [GR-9.1.3-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.3 (Files): an external file connector is one
      *> connector for the run unit. The DISPLAY lines of its .out are
      *> what that requires of this program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTIX3.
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
           CALL "INIX3"
           MOVE "OUT1" TO R
           WRITE R
           DISPLAY "OUTER WRITE " FS
           CLOSE F
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIX3.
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
           MOVE "IN01" TO R2
           WRITE R2
           DISPLAY "INNER WRITE UNOPENED " FS2
           OPEN OUTPUT F
           DISPLAY "INNER OPEN " FS2
           CLOSE F
           GOBACK.
       END PROGRAM INIX3.
       END PROGRAM OUTIX3.
