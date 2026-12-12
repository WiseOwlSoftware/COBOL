      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_2_2
      *> rules: [1985-FMT-IX.4.2.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.2.2 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K1.
           SELECT F2 ASSIGN TO DISK2
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05 K1 PIC X(4).
           05 D1 PIC X(3).
       FD  F2.
       01  R2.
           05 K2 PIC X(4).
           05 D2 PIC X(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1 F2.
           MOVE "AAAA" TO K1.
           MOVE "ONE" TO D1.
           WRITE R1 INVALID KEY DISPLAY "W1 ERR".
           MOVE "BBBB" TO K2.
           MOVE "TWO" TO D2.
           WRITE R2 INVALID KEY DISPLAY "W2 ERR".
           CLOSE F1 F2.
           OPEN INPUT F1 F2.
           READ F1 AT END DISPLAY "E1".
           READ F2 AT END DISPLAY "E2".
           DISPLAY D1.
           DISPLAY D2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM CLSTST.
      *>--- test
      *> id: pb140_close_status-indexed-use-85
      *> rules: [1985-GR-IX.4.2.4-1, 1985-GR-IX.4.2.4-3, 1985-GR-IX.4.2.4-4, 1985-GR-IX.4.2.4-6]
      *> accept: [85]
      *> main: yes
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
      *>--- test
      *> id: 1985-GR-IX_4_2_4-2
      *> rules: [1985-GR-IX.4.2.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.2.4 GR2 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKT.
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
           EXIT PROGRAM.
       END PROGRAM LOCKT.
      *>--- test
      *> id: 1985-GR-IX_4_2_4-2-use-85
      *> rules: [1985-GR-IX.4.2.4-2]
      *> accept: [85]
      *> main: yes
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
