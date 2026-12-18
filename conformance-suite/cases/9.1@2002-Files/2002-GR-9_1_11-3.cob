      *>--- conformance-case
      *> id: 2002-GR-9_1_11-3
      *> rules: [2002-GR-9.1.11-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.11 GR3 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EOFTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "EOFTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY F-REC
           END-READ
           READ F
               AT END DISPLAY "EOF2"
               NOT AT END DISPLAY "REC2"
           END-READ
           DISPLAY WS-FS
           CLOSE F
           STOP RUN.
