      *>--- conformance-case
      *> id: 1985-GR-IX_4_4_4-1-use-85
      *> rules: [1985-GR-IX.4.4.4-1, 1985-GR-IX.2.3.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR1: "The successful execution of an OPEN
      *> statement determines the availability of the file and results
      *> in the file being in an open mode." §1985:IX.1.3.4 p3: "any
      *> that begin with the digit 3 or 4" Table 1: an available file
      *> opens normally for input (a record is found, an empty file is
      *> at end), an absent OPTIONAL file opens normally and its first
      *> READ is at end, and an absent file that is not OPTIONAL makes
      *> the OPEN unsuccessful (status 35). A use-ends-run test
      *> (kb/Work PB6888): the one critical status is shown inside the
      *> USE procedure, which ends the run unit with STOP RUN, so what
      *> the implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688811.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
           SELECT OPTIONAL OPT-FILE ASSIGN TO IXOPT
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OPT-KEY.
           SELECT NO-FILE ASSIGN TO IXNONE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS NO-KEY
               FILE STATUS IS NO-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       FD  OPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OPT-REC.
           05  OPT-KEY  PIC X(4).
           05  OPT-DATA PIC X(6).
       FD  NO-FILE
           LABEL RECORDS ARE STANDARD.
       01  NO-REC.
           05  NO-KEY   PIC X(4).
           05  NO-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  NO-STAT      PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       NO-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NO-FILE.
       NO-PARA.
           DISPLAY "UNSUCCESSFUL " NO-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001" TO IX-KEY.
           MOVE "RECORD" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN OUTPUT IX-FILE.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD FOUND".
           CLOSE IX-FILE.
           OPEN INPUT OPT-FILE.
           READ OPT-FILE
               AT END DISPLAY "OPTIONAL AT END"
               NOT AT END DISPLAY "OPTIONAL RECORD".
           CLOSE OPT-FILE.
           OPEN INPUT NO-FILE.
           STOP RUN.
