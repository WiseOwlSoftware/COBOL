      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_9_2
      *> rules: [1985-FMT-IX.4.9.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.9.2 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05 WS-KEY  PIC X(4) VALUE "0001".
           05 WS-DATA PIC X(10) VALUE "FIRST".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           WRITE IDX-REC FROM WS-REC
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY DISPLAY "WRITTEN 1"
           END-WRITE.
           WRITE IDX-REC FROM WS-REC
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY DISPLAY "WRITTEN 2"
           END-WRITE.
           CLOSE IDX-FILE.
           EXIT PROGRAM.
       END PROGRAM WRTIDX.
      *>--- test
      *> id: 1985-GR-IX_4_9_4-1
      *> rules: [1985-GR-IX.4.9.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.9.4 GR1 (THE WRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXWRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS D-STAT.
           SELECT SEQ-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN-FILE
           LABEL RECORDS ARE STANDARD.
       01  D-REC.
           05  D-KEY  PIC X(4).
           05  D-DATA PIC X(10).
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  S-REC.
           05  S-KEY  PIC X(4).
           05  S-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  D-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYN-FILE.
       ERR-PARA.
           DISPLAY "USE " D-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT DYN-FILE.
           MOVE "0002" TO D-KEY.
           MOVE "OUTPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "OUTPUT OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN I-O DYN-FILE.
           MOVE "0001" TO D-KEY.
           MOVE "I-O" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "I-O OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN EXTEND SEQ-FILE.
           MOVE "0003" TO S-KEY.
           MOVE "EXTEND" TO S-DATA.
           WRITE S-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "EXTEND OK"
           END-WRITE.
           CLOSE SEQ-FILE.
           OPEN INPUT DYN-FILE.
           MOVE "0004" TO D-KEY.
           MOVE "INPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE.
           EXIT PROGRAM.
       END PROGRAM IXWRT.
      *>--- test
      *> id: 1985-GR-IX_4_9_4-1-use-85
      *> rules: [1985-GR-IX.4.9.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.9.4 GR1: "must be open in the output, I-O, or
      *> extend mode at the time of the execution of this statement." A
      *> WRITE succeeds in the output, I-O and extend modes; one on a
      *> file open for input ends with status 48 (§1985:IX.1.3.4
      *> GRL2.5g). A use-ends-run test (kb/Work PB6888): the one
      *> critical status is shown inside the USE procedure, which ends
      *> the run unit with STOP RUN, so what the implementor does after
      *> a critical status (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688825.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS D-KEY
               FILE STATUS IS D-STAT.
           SELECT SEQ-FILE ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS S-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN-FILE
           LABEL RECORDS ARE STANDARD.
       01  D-REC.
           05  D-KEY  PIC X(4).
           05  D-DATA PIC X(10).
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  S-REC.
           05  S-KEY  PIC X(4).
           05  S-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  D-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON DYN-FILE.
       ERR-PARA.
           DISPLAY "USE " D-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT DYN-FILE.
           MOVE "0002" TO D-KEY.
           MOVE "OUTPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "OUTPUT OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN I-O DYN-FILE.
           MOVE "0001" TO D-KEY.
           MOVE "I-O" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "I-O OK"
           END-WRITE.
           CLOSE DYN-FILE.
           OPEN EXTEND SEQ-FILE.
           MOVE "0003" TO S-KEY.
           MOVE "EXTEND" TO S-DATA.
           WRITE S-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "EXTEND OK"
           END-WRITE.
           CLOSE SEQ-FILE.
           OPEN INPUT DYN-FILE.
           MOVE "0004" TO D-KEY.
           MOVE "INPUT" TO D-DATA.
           WRITE D-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "WRITTEN"
           END-WRITE.
           STOP RUN.
