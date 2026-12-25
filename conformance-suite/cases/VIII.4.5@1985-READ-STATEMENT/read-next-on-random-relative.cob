      *>--- conformance-case
      *> id: read-next-on-random-relative
      *> rules: [1985-SR-VIII.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-next-on-random-relative-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR4: "Format 2 is used for files in random
      *> access mode". The NEXT phrase belongs to format 1 alone. A USE
      *> procedure stands for the INVALID KEY phrase, so the statement
      *> breaks no other rule. A compiler that knows format 1 by the AT
      *> END phrase only accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610R2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  D PIC X(4).
       WORKING-STORAGE SECTION.
       01  K PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K.
           MOVE "REC1" TO D.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
<<         READ F NEXT RECORD.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
