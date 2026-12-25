      *>--- conformance-case
      *> id: pb352-start-length-non-indexed-control
      *> rules: [SR-14.9.41.3-8, 2014-SR-14.9.37.2-8,
      *>    2002-SR-14.8.37.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb352-start-length-non-indexed: the LENGTH phrase is
      *> not specified for a relative file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P352LEN8.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "p352len8s.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
           SELECT RLF ASSIGN TO "p352len8r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-RK.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       FD RLF.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RLF
           CLOSE RLF
           OPEN INPUT RLF
           MOVE 1 TO WS-RK
           START RLF KEY IS = WS-RK
               INVALID KEY CONTINUE
           END-START
           CLOSE RLF
           DISPLAY "DONE"
           STOP RUN.
