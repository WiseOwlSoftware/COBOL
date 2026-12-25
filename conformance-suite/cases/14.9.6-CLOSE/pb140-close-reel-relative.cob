      *>--- conformance-case
      *> id: pb140-close-reel-relative
      *> rules: [SR-14.9.6.3-1, 2014-SR-14.9.6.2-1, 2002-SR-14.8.6.2-1,
      *>    GR-9.1.9-p1, 2014-GR-9.1.9-p1, 2002-GR-9.1.9-p1]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the REEL phrase names a file whose entry says
      *>    RELATIVE"}
      *> control: pb140-close-reel-relative-ok
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §2023:14.9.6.3 SR1: "The NO REWIND, REEL, and UNIT phrases may
      *> be used only with files that are of sequential organization."
      *> §2023:9.1.9: the terms reel and unit "are applicable only to
      *> files with sequential organization". §2014:14.9.6.2 SR1,
      *> §2014:9.1.9, §2002:14.8.6.2 SR1 and §2002:9.1.9 say the same.
      *> R is relative. The control makes it sequential. Fails if the
      *> marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "pb140n4.dat"
               ORGANIZATION IS RELATIVE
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
<<         CLOSE R REEL
           DISPLAY "DONE"
           STOP RUN.
