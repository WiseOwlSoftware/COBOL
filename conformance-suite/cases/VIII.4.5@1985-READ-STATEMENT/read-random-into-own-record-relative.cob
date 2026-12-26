      *>--- conformance-case
      *> id: read-random-into-own-record-relative
      *> rules: [1985-SR-VIII.4.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-random-into-own-record-relative-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR1: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> must not be the same storage area." The READ is of format 2
      *> (random), and R2 is the second record of F.
      *> Fails if only a sequential READ is held to the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrrel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE.
           CLOSE F.
           OPEN INPUT F.
<<         READ F INTO R2 INVALID KEY DISPLAY "NONE" END-READ.
           CLOSE F.
           DISPLAY "W=" W.
           STOP RUN.
