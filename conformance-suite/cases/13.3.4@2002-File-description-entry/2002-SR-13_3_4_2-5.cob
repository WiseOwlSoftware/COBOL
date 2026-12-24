      *>--- conformance-case
      *> id: 2002-SR-13_3_4_2-5
      *> rules: [2002-SR-13.3.4.2-5, 2014-SR-13.4.4.2-5]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:13.3.4.2 SR5 (File description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR5:
      *> 'If the FORMAT clause is specified, variable-length records
      *> shall be specified'; FORMAT GR10 leaves the representation, so
      *> the length read back, to the implementor; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "VARFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           FORMAT CHARACTER DATA
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON WS-LEN.
       01  VREC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE 5 TO WS-LEN
           MOVE "HELLO" TO VREC
           WRITE VREC
           MOVE 3 TO WS-LEN
           MOVE "ABC" TO VREC
           WRITE VREC
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
           DISPLAY VREC(1:5)
           READ VFILE
           DISPLAY VREC(1:3)
           CLOSE VFILE
           STOP RUN.
