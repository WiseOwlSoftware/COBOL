      *>--- conformance-case
      *> id: pb699-relative-key-with-p
      *> rules: [2002-SR-12.3.4.13.2-2, 2014-SR-12.4.4.12.2-2,
      *>    SR-12.4.5.13.3-2, 1985-SR-VIII.2.4.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb699-relative-key-with-p-control
      *> source-format: fixed
      *>---
      *> The relative key item has the picture symbol P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P699LKN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lkn.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
<<             RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(3)P.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RLF
           CLOSE RLF
           STOP RUN.
