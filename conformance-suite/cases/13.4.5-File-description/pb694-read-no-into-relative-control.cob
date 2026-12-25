      *>--- conformance-case
      *> id: pb694-read-no-into-relative-control
      *> rules: [SR-13.4.5.3-3, 2014-SR-13.4.4.2-3, 2002-SR-13.3.4.2-3]
      *> accept: {from: 2002}
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> The control of pb694-read-no-into-relative: the READ statement
      *> has an INTO phrase, and the record comes back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB694N2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb694n2c.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RLF RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       01  W-IN PIC X(5) VALUE "HELLO".
       01  W-OUT PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RLF
           WRITE FILE RLF FROM W-IN
               INVALID KEY DISPLAY "WRONG: WRITE"
           END-WRITE
           CLOSE RLF
           OPEN INPUT RLF
           READ RLF INTO W-OUT
               INVALID KEY DISPLAY "WRONG: READ"
           END-READ
           CLOSE RLF
           DISPLAY W-OUT
           STOP RUN.
