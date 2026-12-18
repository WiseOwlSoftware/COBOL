      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-4-legal
      *> rules: [2002-SR-14.8.47.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR4 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTFN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRTFN.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(10) VALUE "abcdeFGhij".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE OUT-REC FROM FUNCTION UPPER-CASE(WS-SRC)
           WRITE OUT-REC FROM FUNCTION REVERSE(WS-SRC)
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
           DISPLAY "[" OUT-REC "]"
           READ OUT-FILE
           DISPLAY "[" OUT-REC "]"
           CLOSE OUT-FILE
           STOP RUN.
