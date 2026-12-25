      *>--- conformance-case
      *> id: read-random-with-not-invalid-key-alone
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-random-with-not-invalid-key-alone-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The READ
      *> statement has the NOT INVALID KEY phrase only, and the program
      *> has no declaratives. A compiler that is content with any
      *> conditional phrase accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610R4.DAT"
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
       MAIN-P.
           OPEN OUTPUT F.
           MOVE 1 TO K.
           MOVE "REC1" TO D.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           MOVE 1 TO K.
<<         READ F NOT INVALID KEY DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
