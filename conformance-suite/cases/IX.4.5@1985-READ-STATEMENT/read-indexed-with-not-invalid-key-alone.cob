      *>--- conformance-case
      *> id: read-indexed-with-not-invalid-key-alone
      *> rules: [1985-SR-IX.4.5.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: read-indexed-without-invalid-key-or-use-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR7: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The random
      *> READ has the NOT INVALID KEY phrase only, and the program has
      *> no declaratives. A compiler that is content with any
      *> conditional phrase accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "M18RD.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS RANDOM
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
           MOVE "0001" TO K.
<<         READ F NOT INVALID KEY DISPLAY "FOUND" END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
