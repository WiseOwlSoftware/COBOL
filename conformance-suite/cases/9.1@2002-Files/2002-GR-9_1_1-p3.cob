      *>--- conformance-case
      *> id: 2002-GR-9_1_1-p3
      *> rules: [2002-GR-9.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.1 p3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WRONG: Portability
      *> rule: no group holding numerics MOVEd and read back as
      *> characters; READ INTO moves R1 (holds R-ID PIC 9(2)) to WS-REC
      *> and DISPLAYs its bytes; by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGREC2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOGREC2.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1.
          05 R-ID   PIC X(2).
          05 R-NAME PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-REC PIC X(7).
       01 EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "01" TO R-ID
           MOVE "ALPHA" TO R-NAME
           WRITE R1
           MOVE "02" TO R-ID
           MOVE "BRAVO" TO R-NAME
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           PERFORM UNTIL EOF-FLAG = "Y"
              READ F1 INTO WS-REC
                 AT END MOVE "Y" TO EOF-FLAG
                 NOT AT END DISPLAY WS-REC
              END-READ
           END-PERFORM
           CLOSE F1
           STOP RUN.
