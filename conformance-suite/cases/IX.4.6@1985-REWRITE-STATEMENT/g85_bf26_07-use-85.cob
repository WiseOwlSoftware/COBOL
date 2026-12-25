      *>--- conformance-case
      *> id: g85_bf26_07-use-85
      *> rules: [1985-GR-IX.4.6.4-8, 1985-GR-IX.1.3.4-L2.5,
      *>     1985-GR-IX.4.6.4-1]
      *> accept: [85, 2002]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR8: "The execution of the REWRITE statement
      *> causes the value of the I-O status of the file-name associated
      *> with record-name-1 to be updated." §1985:IX.1.3.4 p3: "any
      *> that begin with the digit 3 or 4" A REWRITE sets the I-O
      *> status (00), the record read back is the one rewritten, and a
      *> REWRITE on a file open for input ends with status 49
      *> (§1985:IX.1.3.4 GRL2.5h). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688822.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "bf2607.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  IX-KEY  PIC X(4).
           05  IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-1.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "DATA01" TO IX-DATA.
           WRITE IX-REC.
           MOVE "K002" TO IX-KEY.
           MOVE "DATA02" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE "K001" TO IX-KEY.
           MOVE "NEW-01" TO IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW1 INV " WS-STAT.
           DISPLAY "RW1 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "K001" TO IX-KEY.
           READ IX-FILE INVALID KEY DISPLAY "RD1 INV " WS-STAT.
           DISPLAY "RD1 " IX-DATA.
           MOVE "99" TO WS-STAT.
           REWRITE IX-REC INVALID KEY DISPLAY "RW3 INV " WS-STAT.
           STOP RUN.
