      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-7
      *> rules: [2002-SR-14.8.37.2-7, 2014-SR-14.9.37.2-7,
      *>    2014-FMT-14.9.37.1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-26, 2014-A.3-34]
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.2 SR7 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR7: Record-key-name-1 shall be specified with the
      *> SOURCE phrase in the RECORD KEY clause; GR17e compares the key
      *> areas "according to the collating sequence of the file"; what
      *> the text leaves to the implementor, which this test does not
      *> show: B.3: "The capability of specifying the SOURCE phrase of
      *> the RECORD KEY clause is dependent on an operating environment
      *> that supports this capability." A compiler may lack SOURCE
      *> keys. The >= ordering of AA02 vs AB01 also uses the native
      *> sequence (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-26); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STSPLIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "STSPLIT.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS SPLIT-KEY SOURCE IS K1 K2
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05  K1  PIC XX.
           05  TXT PIC X(6).
           05  K2  PIC XX.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "AA" TO K1 MOVE "02" TO K2 MOVE "REC-A2" TO TXT
           WRITE IREC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           MOVE "AB" TO K1 MOVE "01" TO K2 MOVE "REC-B1" TO TXT
           WRITE IREC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           MOVE "AA" TO K1 MOVE "01" TO K2 MOVE "REC-A1" TO TXT
           WRITE IREC INVALID KEY DISPLAY "WRITE ERR" END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "AA" TO K1
           MOVE "02" TO K2
           START IFILE KEY IS = SPLIT-KEY
               INVALID KEY DISPLAY "START ERR"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY TXT
           CLOSE IFILE
           STOP RUN.
