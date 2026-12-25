      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-4-control
      *> rules: [2002-SR-14.8.29.2-5, 2014-SR-14.9.29.2-4,
      *>    SR-14.9.30.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_29_2-4: the READ statement has
      *> none of the phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4AUTO-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sr4.dat" LOCK MODE IS AUTOMATIC.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "ABCD" TO R
           WRITE R
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NONE" END-READ
           DISPLAY R
           CLOSE F
           STOP RUN.
