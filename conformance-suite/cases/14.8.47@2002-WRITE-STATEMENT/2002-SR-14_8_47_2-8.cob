      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-8
      *> rules: [2002-SR-14.8.47.2-8]
      *> accept: [2002, 2014]
      *> requires: [A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR8 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR8:
      *> FILE phrase with identifier-1 holding no USAGE OBJECT REFERENCE
      *> item is permitted. But WS-DATA holds numeric WS-B, written then
      *> read back as characters via OUT-REC; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRFILE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "WRFILE.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-FILE.
       01 OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-DATA.
          05 WS-A PIC X(5) VALUE "HELLO".
          05 WS-B PIC X(5) VALUE "12345".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           WRITE FILE OUT-FILE FROM WS-DATA
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY OUT-REC
           CLOSE OUT-FILE
           STOP RUN.
