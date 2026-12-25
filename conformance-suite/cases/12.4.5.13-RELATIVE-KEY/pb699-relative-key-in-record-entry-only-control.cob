      *>--- conformance-case
      *> id: pb699-relative-key-in-record-entry-only-control
      *> rules: [SR-12.4.5.13.3-3, 2014-SR-12.4.4.12.2-3,
      *>    2002-SR-12.3.4.13.2-3, 1985-SR-VIII.2.4.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb699-relative-key-in-record-entry-only:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKIK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lkiK.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC.
          05 RL-RK PIC 9(4).
          05 RL-FILLER PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           CLOSE RLF
           STOP RUN.
