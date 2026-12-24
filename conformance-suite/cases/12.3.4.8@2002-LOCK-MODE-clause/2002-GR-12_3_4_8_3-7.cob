      *>--- conformance-case
      *> id: 2002-GR-12_3_4_8_3-7
      *> rules: [2002-GR-12.3.4.8.3-7, 2014-FMT-12.4.4.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-16, 2002-B.3-28, 2014-A.3-26, 2014-A.4.6]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.8.3 GR7 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: If the implementor-specified maximum record locks per
      *> file connector is one, how can a program observe MULTIPLE
      *> differing from single record locking, given a second lock may
      *> be refused? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKMULT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "LOCKMF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-K
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-K PIC 9(4).
       01  FS   PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE 1 TO WS-K
           MOVE "AAAAA" TO F-REC
           WRITE F-REC
           MOVE 2 TO WS-K
           MOVE "BBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           MOVE 1 TO WS-K
           READ F WITH LOCK
           DISPLAY "READ1 " FS
           DISPLAY "REC1 " F-REC
           UNLOCK F
           CLOSE F
           STOP RUN.
