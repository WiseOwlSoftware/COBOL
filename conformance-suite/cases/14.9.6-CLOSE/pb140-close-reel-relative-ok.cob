      *>--- conformance-case
      *> id: pb140-close-reel-relative-ok
      *> rules: [SR-14.9.6.3-1, 2014-SR-14.9.6.2-1, 2002-SR-14.8.6.2-1,
      *>    GR-9.1.9-p1, 2014-GR-9.1.9-p1, 2002-GR-9.1.9-p1]
      *> accept: {from: 2002}
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> The control of pb140-close-reel-relative: the same program
      *> with a sequential file. CLOSE REEL is allowed for it on any
      *> medium, so the program goes on and prints DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "pb140n4.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT R
           MOVE "ABCDEFGH" TO R-REC
           WRITE R-REC
           CLOSE R REEL
           DISPLAY "DONE"
           STOP RUN.
