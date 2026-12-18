      *>--- conformance-case
      *> id: 2002-GR-9_1_8-p2-legal
      *> rules: [2002-GR-9.1.8-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.8 p2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-F ASSIGN TO "RELACC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY1
               FILE STATUS IS WS-ST1.
           SELECT DYN-F ASSIGN TO "RELACC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY2
               FILE STATUS IS WS-ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-F.
       01  SEQ-REC PIC X(10).
       FD  DYN-F.
       01  DYN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY1 PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       01  WS-ST1  PIC XX.
       01  WS-ST2  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-F
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BRAVO" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "CHARLIE" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-F
           OPEN INPUT DYN-F
           MOVE 3 TO WS-KEY2
           READ DYN-F
               INVALID KEY DISPLAY "KEY 3 MISSING"
               NOT INVALID KEY DISPLAY DYN-REC
           END-READ
           MOVE 1 TO WS-KEY2
           READ DYN-F
               INVALID KEY DISPLAY "KEY 1 MISSING"
               NOT INVALID KEY DISPLAY DYN-REC
           END-READ
           READ DYN-F NEXT RECORD
               AT END DISPLAY "NO NEXT"
               NOT AT END DISPLAY DYN-REC
           END-READ
           CLOSE DYN-F
           STOP RUN.
