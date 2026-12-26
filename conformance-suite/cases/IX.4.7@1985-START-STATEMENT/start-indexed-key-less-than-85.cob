      *>--- conformance-case
      *> id: start-indexed-key-less-than-85
      *> rules: [1985-FMT-IX.4.7.2]
      *> flag: {kind: syntax, at: [85]}
      *> control: start-without-invalid-key-indexed-85-control
      *> source-format: fixed
      *>---
      *> The general format of §1985:IX.4.7.2 prints the relational
      *> operators of the KEY phrase: EQUAL, GREATER, NOT LESS and
      *> GREATER OR EQUAL, in words and in signs. IS LESS THAN is not
      *> one of them. The START statement of COBOL 2002 takes it. Fails
      *> if a compiler has one START statement for all editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18ST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M18ST.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-VAL PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "AAAA" TO IX-KEY
<<         START F1 KEY IS LESS THAN IX-KEY
               INVALID KEY CONTINUE
           END-START
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
