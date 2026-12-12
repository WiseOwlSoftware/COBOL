      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_1_3_4-L2_5
      *> rules: [1985-GR-IX.1.3.4-L2.5]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GRL2.5 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGIC4X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A-FILE ASSIGN TO AFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY
               FILE STATUS IS A-STAT.
           SELECT B-FILE ASSIGN TO BFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS B-KEY
               FILE STATUS IS B-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  A-FILE
           LABEL RECORDS ARE STANDARD.
       01  A-REC.
           05  A-KEY   PIC X(4).
           05  A-DATA  PIC X(10).
       FD  B-FILE
           LABEL RECORDS ARE STANDARD.
       01  B-REC.
           05  B-KEY   PIC X(4).
           05  B-DATA  PIC X(10).
       WORKING-STORAGE SECTION.
       01  A-STAT PIC XX VALUE SPACES.
       01  B-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON A-FILE.
       A-ERR-PARA.
           DISPLAY "CLOSE NOT OPEN " A-STAT.
           OPEN OUTPUT B-FILE.
           OPEN OUTPUT B-FILE.
           DISPLAY "NO ERROR ON SECOND OPEN".
           EXIT PROGRAM.
       B-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON B-FILE.
       B-ERR-PARA.
           DISPLAY "OPEN WHEN OPEN " B-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CLOSE A-FILE.
           DISPLAY "NO ERROR ON CLOSE".
           EXIT PROGRAM.
       END PROGRAM LOGIC4X.
      *>--- test
      *> id: 1985-GR-IX_1_3_4-L2_6
      *> rules: [1985-GR-IX.1.3.4-L2.6]
      *> accept: [85]
      *>---
      *> §1985:IX.1.3.4 GRL2.6 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS IX-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY   PIC X.
           05  IX-DATA  PIC X(9).
       WORKING-STORAGE SECTION.
       01  IX-STAT      PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "A" TO IX-KEY.
           MOVE "FIRST" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY CONTINUE.
           DISPLAY IX-STAT.
           MOVE "A" TO IX-KEY.
           MOVE "SECOND" TO IX-DATA.
           WRITE IX-REC
               INVALID KEY CONTINUE.
           DISPLAY IX-STAT.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM IXSTAT.
      *>--- test
      *> id: pb5924-io-critical-file-status-continues-85
      *> rules: [1985-GR-IX.1.3.4-p3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IX.1.3.4 (cite.py: OK): "the implementor determines what action is taken after the execution of any applicable USE AFTER STANDARD EXCEPTION procedure"
      *> Critical statuses 35 and 42 with no USE procedure but a FILE STATUS clause: after the normal
      *> error processing execution continues (WiseOwl's determination, docs/conformance/7/DOC-A.1-103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOCRIT2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IOCRIT85.DAT"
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
       MAIN-PARA.
           OPEN INPUT IXF.
           DISPLAY "AFTER-OPEN " WS-STAT.
           CLOSE IXF.
           DISPLAY "AFTER-CLOSE " WS-STAT.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM IOCRIT2.
