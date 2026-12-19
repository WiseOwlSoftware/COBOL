      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-3-legal
      *> rules: [2002-SR-14.8.37.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR3 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR17e: keys are compared 'according to the collating sequence
      *> of the file'. START >= A002 and the later STARTs order distinct
      *> values such as A002 and A003 in that sequence; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "STKFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD IFILE.
       01 IREC.
          05 IKEY PIC X(4).
          05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "A003" TO IKEY
           MOVE "THREE" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "A003" TO IKEY
           MOVE SPACES TO IDATA
           START IFILE KEY IS >= IKEY
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY DISPLAY "OK 1"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 1"
           END-READ
           DISPLAY IDATA
           MOVE "A003" TO IKEY
           START IFILE KEY IS GREATER THAN IKEY
               INVALID KEY DISPLAY "NO KEY 2"
               NOT INVALID KEY DISPLAY "OK 2"
           END-START
           MOVE "A003" TO IKEY
           MOVE SPACES TO IDATA
           START IFILE KEY IS EQUAL TO IKEY
               INVALID KEY DISPLAY "INVALID 3"
               NOT INVALID KEY DISPLAY "OK 3"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 3"
           END-READ
           DISPLAY IDATA
           MOVE "A003" TO IKEY
           MOVE SPACES TO IDATA
           START IFILE KEY IS NOT LESS THAN IKEY
               INVALID KEY DISPLAY "INVALID 4"
               NOT INVALID KEY DISPLAY "OK 4"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 4"
           END-READ
           DISPLAY IDATA
           MOVE "A003" TO IKEY
           START IFILE KEY IS > IKEY
               INVALID KEY DISPLAY "NO KEY 5"
               NOT INVALID KEY DISPLAY "OK 5"
           END-START
           CLOSE IFILE
           STOP RUN.
