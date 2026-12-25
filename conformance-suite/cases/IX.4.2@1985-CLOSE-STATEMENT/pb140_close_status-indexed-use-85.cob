      *>--- conformance-case
      *> id: pb140_close_status-indexed-use-85
      *> rules: [1985-GR-IX.4.2.4-1, 1985-GR-IX.4.2.4-3, 1985-GR-IX.4.2.4-4, 1985-GR-IX.4.2.4-6,
      *>    1985-GR-IX.1.3.4-p1, 1985-GR-IX.1.3.4-p3]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.2.4 GR1: "A CLOSE statement may only be executed
      *> for a file in an open mode." §1985:IX.4.2.4 GR3: "The
      *> execution of the CLOSE statement causes the value of the I-O
      *> status associated with file-name-1 to be updated."
      *> §1985:IX.4.2.4 GR4: "If an optional input file is not present,
      *> no end-of-file processing is performed for the file and the
      *> file position indicator is unchanged." §1985:IX.4.2.4 GR6:
      *> "Following the successful execution of a CLOSE statement, the
      *> file is removed from the open mode, and the file is no longer
      *> associated with the file connector." Each successful CLOSE
      *> leaves status 00, including that of an OPTIONAL input file
      *> that is not present (opened 05); the closed file opens again;
      *> a CLOSE of a file that is not in an open mode ends with status
      *> 42 (§1985:IX.1.3.4 GRL2.5b). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688806.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb688806.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb688806g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS G-KEY
               FILE STATUS IS WS-GT.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC.
           05 S-KEY  PIC X(4).
           05 S-DATA PIC X(4).
       FD G.
       01 G-REC.
           05 G-KEY  PIC X(4).
           05 G-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S.
       S-ERR-P.
           DISPLAY "USE " WS-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT S.
           DISPLAY "OPENS=" WS-ST.
           MOVE "K001" TO S-KEY.
           MOVE "DATA" TO S-DATA.
           WRITE S-REC.
           CLOSE S.
           DISPLAY "CLOSE1=" WS-ST.
           OPEN INPUT G.
           DISPLAY "OPTG=" WS-GT.
           CLOSE G.
           DISPLAY "GCLOSE=" WS-GT.
           OPEN INPUT S.
           DISPLAY "REOPEN=" WS-ST.
           READ S AT END DISPLAY "EMPTY".
           DISPLAY "READ=" WS-ST " " S-REC.
           CLOSE S.
           DISPLAY "CLOSE2=" WS-ST.
           CLOSE S.
           STOP RUN.
