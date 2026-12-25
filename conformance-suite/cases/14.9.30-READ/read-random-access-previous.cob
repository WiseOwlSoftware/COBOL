      *>--- conformance-case
      *> id: read-random-access-previous
      *> rules: [2002-SR-14.8.29.2-6, 2014-SR-14.9.29.2-5,
      *>    SR-14.9.30.3-6]
      *> requires: [A.3-39]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-random-access-previous-control
      *>---
      *> The leg of §2002:14.8.29.2 SR6, §2014:14.9.29.2 SR5,
      *> §2023:14.9.30.3 SR6: the PREVIOUS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRAP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrap.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F PREVIOUS RECORD.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
