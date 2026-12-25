      *>--- conformance-case
      *> id: close-later-file-reel-relative
      *> rules: [SR-14.9.6.3-1, 2014-SR-14.9.6.2-1,
      *>    2002-SR-14.8.6.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: close-later-file-reel-relative-ok
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 SR1 (§2014:14.9.6.2 SR1, §2002:14.8.6.2 SR1):
      *> "The NO REWIND, REEL, and UNIT phrases may be used only with
      *> files that are of sequential organization." The first file of
      *> the marked line is sequential, the second relative. Fails if
      *> the phrase is checked for the first file-name of the CLOSE
      *> statement only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLRLAT.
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
<<         CLOSE S REEL R REEL
           DISPLAY "DONE"
           STOP RUN.
