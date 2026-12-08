      *>--- conformance-case
      *> id: 1985-GR-IX_4_4_4-19-use-85
      *> rules: [1985-GR-IX.4.4.4-19]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR19: "A value is placed in the I-O status
      *> associated with file-name to indicate the condition that
      *> caused the OPEN statement to be unsuccessful." The
      *> unsuccessful OPEN INPUT of an absent file sets status 35 and
      *> then executes the USE procedure, which sees that status. A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688812.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS WS-A.
           SELECT OPTIONAL IX-B ASSIGN TO "IXOPEN.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS WS-B.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  A-REC.
           05 A-KEY   PIC X(4).
           05 A-DATA  PIC X(6).
       FD  IX-B.
       01  B-REC.
           05 B-KEY   PIC X(4).
           05 B-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-A       PIC XX VALUE "ZZ".
       01  WS-B       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-A.
       A-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-A.
           OPEN INPUT IX-B.
           DISPLAY "OPTIONAL OPEN OF THE SAME FILE " WS-B.
           CLOSE IX-B.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "BEFORE OPEN, STATUS " WS-A.
           OPEN INPUT IX-A.
           STOP RUN.
