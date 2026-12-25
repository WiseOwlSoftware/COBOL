      *>--- conformance-case
      *> id: 2002-GR-14_8_46_3-8
      *> rules: [2002-GR-14.8.46.3-8, 2014-SR-14.9.46.2-1,
      *>    2014-GR-14.9.46.3-8, 2002-SR-14.8.46.2-1]
      *> accept: [2002, 2014]
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:14.8.46.3 GR8 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: GR8:
      *> identifier-1 'shall be processed by the VALIDATE statement as
      *> though filled or extended on the right ... by spaces'; DISPLAY
      *> WS-LEN shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "VALVAR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON WS-LEN.
       01  R1.
           05  R-A PIC X(5) DESTINATION WS-A.
           05  R-B PIC X(5) DESTINATION WS-B.
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       01  WS-A   PIC X(5).
       01  WS-B   PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "HELLOWORLD" TO R1
           MOVE 5 TO WS-LEN
           WRITE R1
           CLOSE F1
           OPEN INPUT F1
           MOVE "QQQQQQQQQQ" TO R1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           MOVE "ZZZZZ" TO WS-A
           MOVE "ZZZZZ" TO WS-B
           VALIDATE R1
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY "LEN=" WS-LEN-E
           DISPLAY "A=[" WS-A "]"
           DISPLAY "B=[" WS-B "]"
           CLOSE F1
           STOP RUN.
