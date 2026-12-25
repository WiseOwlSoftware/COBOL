      *>--- conformance-case
      *> id: open-extend-relative-dynamic
      *> rules: [2002-SR-14.8.26.2-2, 2014-SR-14.9.26.2-2,
      *>    SR-14.9.27.3-2, 1985-SR-VIII.4.4.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: open-extend-relative-random-control
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.4.3 SR1: "The EXTEND phrase must only be used for
      *> files in the sequential access mode." (§2023:14.9.27.3 SR2,
      *> §2014:14.9.26.2 SR2 and §2002:14.8.26.2 SR2 have the same
      *> limit.) The access mode of F is dynamic, and the statement
      *> stands beside that of open-extend-relative-random: a compiler
      *> that refuses the random access mode alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M609ORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m609ord.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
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
