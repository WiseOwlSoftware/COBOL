      *>--- conformance-case
      *> id: open-extend-relative-random
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VIII.4.4.3-1]
      *> requires: [A.3-34]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-relative-random-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPXRR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opxrr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
<<         OPEN EXTEND F.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
