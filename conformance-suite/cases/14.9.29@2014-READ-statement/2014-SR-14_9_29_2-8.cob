      *>--- conformance-case
      *> id: 2014-SR-14_9_29_2-8
      *> rules: [2002-SR-14.8.29.2-9, 2014-SR-14.9.29.2-8,
      *>    SR-14.9.30.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_29_2-8-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR9, §2014:14.9.29.2 SR8 and §2023:14.9.30.3
      *> SR10: "The KEY phrase may be specified only if ORGANIZATION IS
      *> INDEXED is specified in the file control entry for
      *> file-name-1." F is a relative file, and the KEY phrase names
      *> its relative key. A compiler that refuses the phrase for a
      *> sequential file only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S8CONTROL.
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
<<         READ F KEY IS WS-K INVALID KEY DISPLAY "NONE" END-READ
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
