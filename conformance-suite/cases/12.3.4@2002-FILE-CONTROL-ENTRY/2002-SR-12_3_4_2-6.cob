      *>--- conformance-case
      *> id: 2002-SR-12_3_4_2-6
      *> rules: [2002-SR-12.3.4.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.2 SR6 (File control entry). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Which combinations of data-name-1 with device-name-1,
      *> and of data-name-1 with literal-1, in the ASSIGN clause must a
      *> 2002 compiler accept or require, given the text leaves them to
      *> the implementor? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASGNTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "ASGNTST1"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-REC
           WRITE OUT-REC
           MOVE "WORLD" TO OUT-REC
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY OUT-REC
           READ OUT-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY OUT-REC
           READ OUT-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY "EOF=" WS-EOF
           CLOSE OUT-FILE
           STOP RUN.
