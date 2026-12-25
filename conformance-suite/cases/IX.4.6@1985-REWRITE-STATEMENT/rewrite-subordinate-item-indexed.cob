      *>--- conformance-case
      *> id: rewrite-subordinate-item-indexed
      *> rules: [1985-SR-IX.4.6.3-2]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-subordinate-item-indexed-control
      *>---
      *> The leg of §1985:IX.4.6.3 SR2: an item subordinate to a record
      *> of the file section is no logical record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWIDXS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "rwidxs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IR-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IOF.
       01  IO-REC.
           05 IR-KEY PIC X(3).
           05 IR-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(8) VALUE "AAAaaaaa".
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IOF.
           MOVE "AAAbbbbb" TO IO-REC.
           WRITE IO-REC INVALID KEY DISPLAY "WRITE".
           CLOSE IOF.
           OPEN I-O IOF.
           MOVE "AAAccccc" TO IO-REC.
<<         REWRITE IR-DATA INVALID KEY DISPLAY "KEY".
           CLOSE IOF.
           DISPLAY "DONE".
           STOP RUN.
