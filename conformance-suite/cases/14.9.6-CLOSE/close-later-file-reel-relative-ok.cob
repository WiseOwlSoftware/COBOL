      *>--- conformance-case
      *> id: close-later-file-reel-relative-ok
      *> rules: [SR-14.9.6.3-1, 2014-SR-14.9.6.2-1,
      *>    2002-SR-14.8.6.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> The control of close-later-file-reel-relative: the same
      *> program without the REEL phrase of the relative file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLRLAT-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "clrlats.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT R ASSIGN TO "clrlatr.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       FD R.
       01 R-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S R
           MOVE "ABCDEFGH" TO S-REC
           WRITE S-REC
           MOVE "ABCDEFGH" TO R-REC
           WRITE R-REC
           CLOSE S REEL R
           DISPLAY "DONE"
           STOP RUN.
