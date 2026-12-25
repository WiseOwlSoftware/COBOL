      *>--- conformance-case
      *> id: start-random-access-relative-control
      *> rules: [2002-SR-14.8.37.2-1, 2014-SR-14.9.37.2-1,
      *>    SR-14.9.41.3-1, 1985-SR-VIII.4.7.3-1, 1985-GR-VIII.4.4.4-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of start-random-access-relative: the access mode of the
      *> file is dynamic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNDREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STRNDREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE 1 TO RK
           START F1 KEY IS = RK
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
