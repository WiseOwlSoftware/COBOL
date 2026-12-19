      *>--- conformance-case
      *> id: 2002-GR-14_8_29_3-13
      *> rules: [2002-GR-14.8.29.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR13 (READ statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR13: if the record read is shorter than the
      *> minimum the record descriptions specify, the READ is successful
      *> and an I-O status indicating a record length conflict is set;
      *> what the text leaves to the implementor, which this test does
      *> not show: GR13 measures against the record descriptions
      *> (minimum 10). RFILE's own RECORD clause says FROM 5 TO 20, and
      *> the 5-byte record conforms to that. Which governs, so whether
      *> '04' or '00' is set, is left open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WFILE ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-WFS.
           SELECT RFILE ASSIGN TO "RLENF"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-RFS.
       DATA DIVISION.
       FILE SECTION.
       FD  WFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS.
       01  WREC5 PIC X(5).
       01  WREC20 PIC X(20).
       FD  RFILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS.
       01  RREC10 PIC X(10).
       01  RREC20 PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-WFS PIC XX VALUE SPACES.
       01  WS-RFS PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT WFILE
           MOVE "ABCDE" TO WREC5
           WRITE WREC5
           CLOSE WFILE
           OPEN INPUT RFILE
           READ RFILE
           IF WS-RFS(1:1) = "0"
               DISPLAY "READ SUCCESSFUL"
           ELSE
               DISPLAY "READ UNSUCCESSFUL"
           END-IF
           DISPLAY RREC10(1:5)
           CLOSE RFILE
           STOP RUN.
