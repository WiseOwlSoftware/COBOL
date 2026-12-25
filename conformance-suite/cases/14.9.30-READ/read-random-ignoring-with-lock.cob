      *>--- conformance-case
      *> id: read-random-ignoring-with-lock
      *> rules: [2002-SR-14.8.29.2-4, 2014-SR-14.9.29.2-3,
      *>    SR-14.9.30.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-random-ignoring-with-lock-control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR4, §2014:14.9.29.2 SR3 and §2023:14.9.30.3
      *> SR3 stand under ALL FORMATS: "The LOCK phrase shall not be
      *> specified in the same READ statement as the IGNORING LOCK
      *> phrase." The marked statement is a random READ. A compiler
      *> that makes the check for a sequential READ only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3RIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3RIL.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO FR.
           WRITE FR INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F.
           OPEN INPUT F.
<<         READ F IGNORING LOCK WITH LOCK INVALID KEY CONTINUE END-READ.
           DISPLAY "READ " FR.
           CLOSE F.
           STOP RUN.
