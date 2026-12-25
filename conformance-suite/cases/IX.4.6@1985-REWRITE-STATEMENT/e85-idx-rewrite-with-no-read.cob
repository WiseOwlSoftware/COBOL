      *>--- conformance-case
      *> id: e85-idx-rewrite-with-no-read
      *> rules: [1985-GR-IX.4.6.4-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR2: "the last input-output statement executed
      *> for the associated file prior to the execution of the REWRITE
      *> statement must have been a successfully executed READ
      *> statement." The OPEN statement is the last one before the
      *> REWRITE, and no READ is executed for the file at all, so the
      *> status is 43 (§1985:IX.1.3.4). The record area holds the key of
      *> the record in the file, so a compiler that finds the record by
      *> its key replaces it and prints NOT REFUSED. The USE procedure
      *> ends the run unit: what follows it after a critical status is
      *> the implementor's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWNOREAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO RWNOREADF
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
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
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           DISPLAY "OPEN " WS-STAT.
           MOVE "K001" TO IX-KEY.
           MOVE "BRAVO2" TO IX-DATA.
           REWRITE IX-REC.
           DISPLAY "NOT REFUSED " WS-STAT.
           STOP RUN.
