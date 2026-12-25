      *>--- conformance-case
      *> id: write_sequential_lock_phrase_control
      *> rules: [2002-SR-14.8.47.2-21, 2014-SR-14.9.47.2-21,
      *>    SR-14.9.51.3-22]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_47_2-21: the sequential write file
      *> has manual locking, so both lock phrases are allowed, with and
      *> without the optional word WITH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKWC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "LOCKWC.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC WITH LOCK
           WRITE OUT-REC WITH NO LOCK
           WRITE OUT-REC LOCK
           WRITE OUT-REC NO LOCK
           CLOSE OUT-FILE
           DISPLAY "WRITTEN"
           STOP RUN.
