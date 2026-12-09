      *>--- conformance-case
      *> id: 1985-GR-IX_4_4_4-3-use-85
      *> rules: [1985-GR-IX.4.4.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR3: "When a file is not in an open mode, no
      *> statement may be executed which references the file, either
      *> explicitly or implicitly" A READ of the file after it was
      *> closed ends with status 47 (§1985:IX.1.3.4 GRL2.5f). A use-
      *> ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688813.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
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
           MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY IX-REC.
           CLOSE IX-FILE.
           READ IX-FILE AT END DISPLAY "AT END".
           STOP RUN.
