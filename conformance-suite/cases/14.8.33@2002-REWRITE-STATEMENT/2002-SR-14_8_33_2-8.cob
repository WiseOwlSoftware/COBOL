      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-8
      *> rules: [2002-SR-14.8.33.2-8]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR8 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFUNC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "RWFTEST"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-SRC PIC X(10) VALUE "abcdefghij".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE
           MOVE "0123456789" TO TREC
           WRITE TREC
           CLOSE TFILE
           OPEN I-O TFILE
           READ TFILE
           DISPLAY TREC
           REWRITE FILE TFILE FROM FUNCTION UPPER-CASE(WS-SRC)
           CLOSE TFILE
           OPEN INPUT TFILE
           READ TFILE
           DISPLAY TREC
           CLOSE TFILE
           STOP RUN.
