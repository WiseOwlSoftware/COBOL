      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-8-control
      *> rules: [2002-SR-14.8.29.2-9, 2014-SR-14.9.29.2-8,
      *>    SR-14.9.30.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_29_2-8: the READ statement has no
      *> KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S8CONTROL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(7).
       WORKING-STORAGE SECTION.
       01 WS-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE 1 TO WS-K
           MOVE "ABCDEFG" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           MOVE 1 TO WS-K
           READ F INVALID KEY DISPLAY "NONE" END-READ
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
