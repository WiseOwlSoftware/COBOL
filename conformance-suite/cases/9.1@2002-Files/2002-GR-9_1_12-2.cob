      *>--- conformance-case
      *> id: 2002-GR-9_1_12-2
      *> rules: [2002-GR-9.1.12-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.12 GR2 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> Which condition, if any, causes an input-output statement to
      *> complete with this implementor-defined successful status? The
      *> 2002 text names none, so no portable program can produce it.
      *> Placed from the audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSTAT0X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-ST.
           05 WS-ST1 PIC X.
           05 WS-ST2 PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           DISPLAY "OPEN " WS-ST1
           MOVE "HELLO" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE " WS-ST1
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "READ " WS-ST1
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
