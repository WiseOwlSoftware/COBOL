      *>--- conformance-case
      *> id: 2002-GR-13_3_4-p1
      *> rules: [2002-GR-13.3.4-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.3.4 p1 (File section). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability: DISPLAY OUT-B shows an unedited numeric item (PIC
      *> 9(3)); it must be MOVEd to a numeric-edited item and that item
      *> DISPLAYed instead; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "FDTEST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC.
           05 OUT-A PIC X(5).
           05 OUT-B PIC 9(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       01  WS-B   PIC ZZ9 VALUE ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT OUT-FILE
           MOVE "HELLO" TO OUT-A
           MOVE 42 TO OUT-B
           WRITE OUT-REC
           CLOSE OUT-FILE
           OPEN INPUT OUT-FILE
           READ OUT-FILE
               AT END MOVE "Y" TO WS-EOF
           END-READ
           DISPLAY WS-EOF
           DISPLAY OUT-A
           MOVE OUT-B TO WS-B
           DISPLAY WS-B
           CLOSE OUT-FILE
           STOP RUN.
