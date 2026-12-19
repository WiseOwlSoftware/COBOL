      *>--- conformance-case
      *> id: 2002-SR-12_3_4_6_2-2
      *> rules: [2002-SR-12.3.4.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.6.2 SR2 (COLLATING SEQUENCE clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: SR2 governs alphabet-name-2 of the file control
      *> entry's COLLATING SEQUENCE clause. The test uses only PROGRAM
      *> COLLATING SEQUENCE, and names its own computer-name
      *> GENERIC-COMPUTER; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATCOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT-SEQ FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NFILE ASSIGN TO "NATCOLL.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS NF-KEY
               COLLATING SEQUENCE FOR NATIONAL IS NAT-SEQ.
       DATA DIVISION.
       FILE SECTION.
       FD NFILE.
       01 NF-REC.
          05 NF-KEY PIC N.
          05 NF-TAG PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT NFILE
           MOVE N"A" TO NF-KEY
           MOVE "ONE" TO NF-TAG
           WRITE NF-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE NFILE
           OPEN INPUT NFILE
           MOVE N"A" TO NF-KEY
           READ NFILE
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY NF-TAG
           END-READ
           CLOSE NFILE
           STOP RUN.
