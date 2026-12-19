      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-6
      *> rules: [2002-GR-14.8.29.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR6 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6: Whether record locking is in effect is
      *> determined by the rules specified in 12.3.4.8, LOCK MODE
      *> clause; what the text leaves to the implementor, which this
      *> test does not show: B.3 item 28: 'The LOCK MODE clause in the
      *> file control entry and all of the record locking phrases on the
      *> input-output statements are dependent on the capability of the
      *> processor.' A compiler may lack LOCK MODE AUTOMATIC (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-28); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLOCK2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RDLOCKG"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "ALPHA" TO F-REC
           WRITE F-REC
           MOVE "BETA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "R1 " WS-ST " " F-REC
           READ F
           DISPLAY "R2 " WS-ST " " F-REC
           READ F
               AT END DISPLAY "R3 " WS-ST
           END-READ
           CLOSE F
           STOP RUN.
