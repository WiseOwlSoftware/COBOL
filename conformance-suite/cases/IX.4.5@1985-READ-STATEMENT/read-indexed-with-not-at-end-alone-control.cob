      *>--- conformance-case
      *> id: read-indexed-with-not-at-end-alone-control
      *> rules: [1985-SR-IX.4.5.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR7: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The control
      *> of read-indexed-with-not-at-end-alone: the AT END phrase is
      *> there too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M610R5C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M610R5.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  K PIC X(4).
           05  D PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "0001REC1" TO R.
           WRITE R INVALID KEY DISPLAY "INVALID".
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "NONE"
               NOT AT END DISPLAY "FOUND" END-READ.
           DISPLAY D.
           CLOSE F.
           STOP RUN.
