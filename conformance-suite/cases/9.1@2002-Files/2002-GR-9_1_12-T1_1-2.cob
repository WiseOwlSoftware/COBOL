      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_1-2
      *> rules: [2002-GR-9.1.12-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 1 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:9.1.12 Table 1 row 1: a READ with no AT END phrase that
      *> reaches end of file sets EC-I-O-AT-END, so the file USE
      *> procedure runs and FUNCTION EXCEPTION-STATUS names it (checking
      *> enabled by TURN, §2002:7.2.19).
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATENDNM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "gr912t11.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON TF.
       ERR-PARA.
           IF FUNCTION EXCEPTION-STATUS = "EC-I-O-AT-END"
               DISPLAY "EC-I-O-AT-END " WS-FS(1:1)
           ELSE
               DISPLAY "OTHER " WS-FS
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT TF
           MOVE "RECORD-ONE" TO TF-REC
           WRITE TF-REC
           CLOSE TF
           OPEN INPUT TF
           READ TF
           READ TF
           CLOSE TF
           STOP RUN.
