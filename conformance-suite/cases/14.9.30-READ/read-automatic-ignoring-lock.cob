      *>--- conformance-case
      *> id: read-automatic-ignoring-lock
      *> rules: [2002-SR-14.8.29.2-5, 2014-SR-14.9.29.2-4,
      *>    SR-14.9.30.3-4]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-automatic-ignoring-lock-control
      *>---
      *> The leg of §2002:14.8.29.2 SR5, §2014:14.9.29.2 SR4,
      *> §2023:14.9.30.3 SR4: the IGNORING LOCK phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDAUI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdaui.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K
               LOCK MODE IS AUTOMATIC.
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
<<         READ F IGNORING LOCK INVALID KEY CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
