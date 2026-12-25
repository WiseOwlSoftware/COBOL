      *>--- conformance-case
      *> id: start-random-access-relative
      *> rules: [2002-SR-14.8.37.2-1, 2014-SR-14.9.37.2-1,
      *>    SR-14.9.41.3-1, 1985-SR-VIII.4.7.3-1, 1985-GR-VIII.4.4.4-4]
      *> flag: {kind: syntax, at: {from: 85}, why: "the access mode in the file control entry of F1 and the START statement of F1 are both in the program"}
      *> control: start-random-access-relative-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR1 and §1985:VIII.4.7.3 SR1. The file of the
      *> marked START statement is in random access.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNDREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STRNDREL.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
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
<<         START F1 KEY IS = RK
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
