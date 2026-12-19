      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p5
      *> rules: [2002-GR-9.1.1-p5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p5 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: DISPLAY "COUNT
      *> " CNT shows an unedited numeric item (PIC 9), which the suite's
      *> portability rules forbid; its device form is the implementor's;
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLKREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BLKREC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 BLOCK CONTAINS 3 RECORDS.
       01  R1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  I PIC 9.
       01  EOF-FLAG PIC X VALUE "N".
       01  CNT PIC 9 VALUE 0.
       01  CNT-X PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE "REC" TO R1(1:3)
               MOVE I TO R1(4:1)
               WRITE R1
           END-PERFORM
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL EOF-FLAG = "Y"
               READ F1
                   AT END
                       MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       ADD 1 TO CNT
                       DISPLAY R1
               END-READ
           END-PERFORM
           CLOSE F1
           MOVE CNT TO CNT-X
           DISPLAY "COUNT " CNT-X
           STOP RUN.
