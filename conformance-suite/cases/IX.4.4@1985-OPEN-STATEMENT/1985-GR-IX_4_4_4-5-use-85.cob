      *>--- conformance-case
      *> id: 1985-GR-IX_4_4_4-5-use-85
      *> rules: [1985-GR-IX.4.4.4-5, 1985-FMT-IX.4.4.2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.4.4 GR5: "Following the initial execution of an
      *> OPEN statement for a file, each subsequent OPEN statement
      *> execution for that same file must be preceded by the execution
      *> of a CLOSE statement" The file is opened INPUT, I-O, EXTEND
      *> and INPUT again, each time after a CLOSE; an OPEN with no
      *> CLOSE before it ends with status 41 (§1985:IX.1.3.4 GRL2.5a).
      *> A use-ends-run test (kb/Work PB6888): the one critical status
      *> is shown inside the USE procedure, which ends the run unit
      *> with STOP RUN, so what the implementor does after a critical
      *> status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688814.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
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
           05  IX-DATA PIC X(5).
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
           MOVE "K001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "INPUT " IX-DATA.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "I-O " IX-DATA.
           MOVE "OMEGA" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "REWRITE FAILED".
           CLOSE IX-FILE.
           OPEN EXTEND IX-FILE.
           MOVE "K002" TO IX-KEY.
           MOVE "DELTA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "EXTEND FAILED".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           READ IX-FILE AT END DISPLAY "NO RECORD".
           DISPLAY "FINAL " IX-DATA.
           OPEN INPUT IX-FILE.
           STOP RUN.
