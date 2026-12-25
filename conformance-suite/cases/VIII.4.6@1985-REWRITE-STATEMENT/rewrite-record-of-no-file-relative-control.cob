      *>--- conformance-case
      *> id: rewrite-record-of-no-file-relative-control
      *> rules: [1985-SR-VIII.4.6.3-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> The control of
      *> rewrite-record-of-no-file-relative:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWRELW-C.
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
           REWRITE IO-REC OF IOF INVALID KEY DISPLAY "KEY".
           CLOSE IOF.
           DISPLAY "DONE".
           STOP RUN.
