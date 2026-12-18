      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p8
      *> rules: [2002-GR-9.1.14-p8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p8 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What deterministic, observable result, in a single run unit,
      *> would distinguish a lock set atomically with its I-O statement
      *> from one set separately? Or does atomicity only matter for
      *> concurrent run units? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKATOM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "LOCKTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FSA.
           SELECT FB ASSIGN TO "LOCKTST.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FSB.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  FA-REC PIC X(10).
       FD  FB.
       01  FB-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FSA PIC XX.
       01  WS-FSB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FB
           MOVE "ABCDEFGHIJ" TO FB-REC
           WRITE FB-REC
           CLOSE FB
           DISPLAY "CREATE " WS-FSB
           OPEN INPUT FA SHARING WITH NO OTHER
           DISPLAY "OPEN A " WS-FSA
           OPEN INPUT FB
           DISPLAY "OPEN B " WS-FSB
           CLOSE FA
           DISPLAY "CLOSE A " WS-FSA
           OPEN INPUT FB
           DISPLAY "REOPEN B " WS-FSB
           READ FB
           DISPLAY "READ B " WS-FSB " " FB-REC
           CLOSE FB
           STOP RUN.
