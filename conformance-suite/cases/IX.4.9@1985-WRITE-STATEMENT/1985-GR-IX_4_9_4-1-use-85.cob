      *>--- conformance-case
      *> id: 1985-GR-IX_4_9_4-1-use-85
      *> rules: [1985-GR-IX.4.9.4-1, 1985-GR-IX.1.3.4-L2.5,
      *>    1985-GR-IX.1.3.5-L2.1, 1985-GR-IX.1.3.5-p3]
      *> accept: [85]
      *> requires: [A.3-32, A.3-34]
      *> source-format: fixed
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
