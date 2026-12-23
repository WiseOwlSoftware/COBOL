      *>--- conformance-case
      *> id: 2002-GR-9_1_11-1
      *> rules: [2002-GR-9.1.11-1, 2014-GR-9.1.11-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:9.1.11 GR1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: A
      *> sequential READ after an at end condition finds no valid record
      *> position established, so the READ fails with I-O status 46, a
      *> 4x status, which is fatal; what the text leaves to the
      *> implementor, which this test does not show: 9.1.12 p3: on a
      *> fatal 3x/4x status 'the implementor determines what action is
      *> taken after... any applicable USE EXCEPTION procedure... may
      *> either continue or terminate the run unit'. So the DISPLAY
      *> after the 46 READ may never run; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The declarative ends with STOP RUN: it runs only for the READ
      *> that gets 46 (§2002:9.1.12.6 GR6), a fatal status after whose
      *> USE procedure the implementor may either continue or terminate
      *> the run unit (§2002:9.1.12 p3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "NOPOSF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SEQ-FILE.
       ERR-PARA.
           DISPLAY WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE
           MOVE "AAAAA" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           END-READ
           DISPLAY WS-STAT
           DISPLAY SEQ-REC
           READ SEQ-FILE
               AT END CONTINUE
           END-READ
           DISPLAY WS-STAT
           READ SEQ-FILE
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
