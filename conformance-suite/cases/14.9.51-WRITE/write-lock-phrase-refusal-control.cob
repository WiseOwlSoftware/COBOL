      *>--- conformance-case
      *> id: write-lock-phrase-refusal-control
      *> rules: [SR-14.9.51.3-22, 2014-SR-14.9.47.2-21,
      *>     2002-SR-14.8.47.2-21, FMT-14.9.51.2]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The legal twin of a lock phrase on a file with automatic
      *> locking (ISO 14.9.51.3 SR22): the file locks manually.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WLKOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "C4WLKOKA.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS AUTOMATIC.
           SELECT M ASSIGN TO "C4WLKOKM.dat"
               ORGANIZATION IS RELATIVE
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 A-REC PIC X(4).
       FD M.
       01 M-REC PIC X(4).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT M.
           MOVE "AAAA" TO M-REC.
           WRITE M-REC WITH LOCK.
           WRITE M-REC WITH NO LOCK.
           CLOSE M.
           DISPLAY "OK".
           STOP RUN.
