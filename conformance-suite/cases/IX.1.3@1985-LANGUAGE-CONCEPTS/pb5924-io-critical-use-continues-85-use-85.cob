      *>--- conformance-case
      *> id: pb5924-io-critical-use-continues-85-use-85
      *> rules: [1985-GR-IX.1.3.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.4 p3: "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" §1985:IX.1.3.4 p3: "any that begin with
      *> the digit 3 or 4" An OPEN INPUT of a file that is not present
      *> ends with I-O status 35, a status beginning with 3
      *> (§1985:IX.1.3.4 GRL2.4b), and the applicable USE procedure
      *> runs and shows it. A use-ends-run test (kb/Work PB6888): the
      *> one critical status is shown inside the USE procedure, which
      *> ends the run unit with STOP RUN, so what the implementor does
      *> after a critical status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688801.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688801.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN INPUT IXF.
           STOP RUN.
