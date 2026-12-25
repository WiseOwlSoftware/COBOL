      *>--- conformance-case
      *> id: read-random-relative-not-at-end-85
      *> rules: [1985-SR-VIII.4.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-random-relative-not-at-end-85-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR4: "Format 2 is used for files in random
      *> access mode". The NOT AT END phrase stands in format 1 alone.
      *> The USE procedure stands for the AT END and INVALID KEY
      *> phrases, so the marked READ breaks this rule only. Fails if a
      *> compiler looks for AT END and NEXT and passes over NOT AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RA.DAT"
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
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
<<         READ F NOT AT END DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
