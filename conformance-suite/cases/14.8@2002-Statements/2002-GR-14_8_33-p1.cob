      *>--- conformance-case
      *> id: 2002-GR-14_8_33-p1
      *> rules: [2002-GR-14.8.33-p1, 2014-GR-14.9.33-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-19, 2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33 p1 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE1 ASSIGN TO "RWTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE1.
       01  REC1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE1
           MOVE "AAAAA" TO REC1
           WRITE REC1
           MOVE "BBBBB" TO REC1
           WRITE REC1
           MOVE "CCCCC" TO REC1
           WRITE REC1
           CLOSE FILE1
           OPEN I-O FILE1
           READ FILE1
           READ FILE1
           MOVE "XXXXX" TO REC1
           REWRITE REC1
           CLOSE FILE1
           OPEN INPUT FILE1
           PERFORM UNTIL EOF-FLAG = "Y"
               READ FILE1
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY REC1
               END-READ
           END-PERFORM
           CLOSE FILE1
           STOP RUN.
