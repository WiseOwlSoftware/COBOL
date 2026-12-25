      *>--- conformance-case
      *> id: read-random-with-not-invalid-key-alone-control
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The control
      *> of read-random-with-not-invalid-key-alone: the INVALID KEY
      *> phrase is there too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R4C.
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
           READ F INVALID KEY DISPLAY "NONE"
               NOT INVALID KEY DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
