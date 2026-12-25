      *>--- conformance-case
      *> id: pb699-relative-key-not-unsigned-integer-control
      *> rules: [SR-12.4.5.13.3-2, 2014-SR-12.4.4.12.2-2,
      *>    2002-SR-12.3.4.13.2-2, 1985-SR-VIII.2.4.3-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb699-relative-key-not-unsigned-integer:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKNK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lknK.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           CLOSE RLF
           STOP RUN.
