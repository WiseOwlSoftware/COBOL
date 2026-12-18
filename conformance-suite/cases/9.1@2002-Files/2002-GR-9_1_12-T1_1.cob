      *>--- conformance-case
      *> id: 2002-GR-9_1_12-T1_1
      *> rules: [2002-GR-9.1.12-T1.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 Table 1 row 1 (Files). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "ATEND01F"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  TF.
       01  TF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TF
           MOVE "RECORD-ONE" TO TF-REC
           WRITE TF-REC
           CLOSE TF
           OPEN INPUT TF
           READ TF
               AT END MOVE "E" TO WS-FLAG
           END-READ
           DISPLAY WS-FLAG
           READ TF
               AT END MOVE "Y" TO WS-FLAG
           END-READ
           DISPLAY WS-FLAG
           DISPLAY WS-FS(1:1)
           CLOSE TF
           STOP RUN.
