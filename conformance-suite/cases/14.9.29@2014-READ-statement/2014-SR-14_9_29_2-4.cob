      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-4
      *> rules: [2002-SR-14.8.29.2-5, 2014-SR-14.9.29.2-4,
      *>    SR-14.9.30.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_29_2-4-control
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR5, §2014:14.9.29.2 SR4 and §2023:14.9.30.3
      *> SR4: "If automatic locking has been specified for file-name-1,
      *> none of the phrases IGNORING LOCK, WITH LOCK, or WITH NO LOCK
      *> shall be specified." The marked statement is a sequential READ
      *> of a file with LOCK MODE IS AUTOMATIC. A compiler that makes
      *> the check for a random READ only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4AUTO.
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
<<         READ F IGNORING LOCK AT END DISPLAY "NONE" END-READ
           DISPLAY R
           CLOSE F
           STOP RUN.
