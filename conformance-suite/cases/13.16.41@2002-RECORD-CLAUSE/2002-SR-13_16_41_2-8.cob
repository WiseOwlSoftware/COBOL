      *>--- conformance-case
      *> id: 2002-SR-13_16_41_2-8
      *> rules: [2002-SR-13.16.41.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.41.2 SR8 (RECORD clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: SR8
      *> 'Integer-5 shall be greater than integer-4' governs format 3
      *> 'RECORD CONTAINS integer-4 TO integer-5'; the test uses format
      *> 2 and DISPLAYs numeric WS-LEN; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VFILE ASSIGN TO "RECVAR.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  VFILE
           RECORD CONTAINS 5 TO 10 CHARACTERS.
       01  SREC PIC X(5).
       01  LREC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT VFILE
           MOVE "ABCDE" TO SREC
           WRITE SREC
           MOVE "0123456789" TO LREC
           WRITE LREC
           CLOSE VFILE
           OPEN INPUT VFILE
           READ VFILE
           DISPLAY SREC
           READ VFILE
           DISPLAY LREC
           CLOSE VFILE
           STOP RUN.
