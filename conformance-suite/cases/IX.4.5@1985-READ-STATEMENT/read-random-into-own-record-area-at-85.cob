      *>--- conformance-case
      *> id: read-random-into-own-record-area-at-85
      *> rules: [1985-SR-IX.4.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-random-into-own-record-area-control-at-85
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR2, ALL FORMATS: "The storage area associated
      *> with identifier-1 and the record area associated with
      *> file-name-1 shall not be the same storage area." The READ is
      *> of format 2 (random), and R2 is the second record of F. A
      *> compiler that asks this of the sequential READ only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrnd.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAA" TO K
           WRITE R INVALID KEY DISPLAY "NOT WRITTEN" END-WRITE
           CLOSE F
           OPEN INPUT F
           MOVE "AAAA" TO K
<<         READ F INTO R2 INVALID KEY DISPLAY "NONE" END-READ
           CLOSE F
           DISPLAY "W=" W
           STOP RUN.
