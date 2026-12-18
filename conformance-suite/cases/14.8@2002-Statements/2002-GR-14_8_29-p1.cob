      *>--- conformance-case
      *> id: 2002-GR-14_8_29-p1
      *> rules: [2002-GR-14.8.29-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29 p1 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 W-DUMMY PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "AAA" TO F-REC
           WRITE F-REC
           MOVE "BBB" TO F-REC
           WRITE F-REC
           MOVE "CCC" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ
           READ F
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ
           READ F
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ
           READ F
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-REC
           END-READ
           CLOSE F
           STOP RUN.
