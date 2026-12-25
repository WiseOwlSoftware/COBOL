      *>--- conformance-case
      *> id: rewrite-record-of-no-file-relative
      *> rules: [1985-SR-VIII.4.6.3-2]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: rewrite-record-of-no-file-relative-control
      *>---
      *> The leg of §1985:VIII.4.6.3 SR2: a record of the
      *> working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWRELW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IOF ASSIGN TO "rwrelw.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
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
<<         REWRITE WS-REC INVALID KEY DISPLAY "KEY".
           CLOSE IOF.
           DISPLAY "DONE".
           STOP RUN.
