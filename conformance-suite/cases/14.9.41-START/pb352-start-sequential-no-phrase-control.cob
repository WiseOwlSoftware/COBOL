      *>--- conformance-case
      *> id: pb352-start-sequential-no-phrase-control
      *> rules: [SR-14.9.41.3-2, 2014-SR-14.9.37.2-2,
      *>    2002-SR-14.8.37.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of pb352-start-sequential-no-phrase: the FIRST phrase
      *> is specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P352NOPH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "p352noph.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF
           MOVE "AAAAA" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
           START SQF FIRST END-START
           CLOSE SQF
           DISPLAY "DONE"
           STOP RUN.
