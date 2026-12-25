      *>--- conformance-case
      *> id: 1985-GR-IX_4_2_4-2-use-85
      *> rules: [1985-GR-IX.4.2.4-2, 1985-FMT-IX.4.2.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.2.4 GR2: "The results of executing each type of
      *> CLOSE for this category of file are summarized in the
      *> following table." §1985:IX.1.3.4 p3: "any that begin with the
      *> digit 3 or 4" CLOSE closes the file (A) and CLOSE WITH LOCK
      *> also locks it (B): the file reads back after the first and
      *> ends the later OPEN with status 38 (§1985:IX.1.3.4 GRL2.4d). A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688807.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXF
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "ABCDEF" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "EMPTY".
           DISPLAY "REOPENED " IX-DATA.
           CLOSE IX-FILE WITH LOCK.
           DISPLAY "CLOSED " WS-STAT.
           OPEN INPUT IX-FILE.
           STOP RUN.
