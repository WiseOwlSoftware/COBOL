      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-2
      *> rules: [2002-SR-13.16.22.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.2 SR2 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTRULE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FMT-FILE ASSIGN TO "FMTFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FMT-FILE
           FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 6 CHARACTERS.
       01  FMT-REC.
           05  FMT-KEY   PIC X(3).
           05  FMT-NUM   PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-OUT.
           05  WS-KEY    PIC X(3).
           05  WS-NUM    PIC 9(3).
       01  WS-IN         PIC X(6).
       01  WS-ALT        PIC X(6) VALUE "QRSTUV".
       01  WS-ALT-R REDEFINES WS-ALT.
           05  WS-ALT-A  PIC X(3).
           05  WS-ALT-B  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO WS-KEY
           MOVE 123 TO WS-NUM
           OPEN OUTPUT FMT-FILE
           WRITE FMT-REC FROM WS-OUT
           MOVE "XYZ" TO WS-KEY
           MOVE 7 TO WS-NUM
           WRITE FMT-REC FROM WS-OUT
           CLOSE FMT-FILE
           OPEN INPUT FMT-FILE
           READ FMT-FILE INTO WS-IN
           DISPLAY WS-IN
           READ FMT-FILE
           DISPLAY FMT-KEY " " FMT-NUM
           CLOSE FMT-FILE
           DISPLAY WS-ALT-B
           STOP RUN.
