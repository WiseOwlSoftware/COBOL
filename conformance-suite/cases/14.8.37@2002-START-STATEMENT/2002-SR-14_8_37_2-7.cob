      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-7
      *> rules: [2002-SR-14.8.37.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.2 SR7 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
           START IFILE KEY IS >= SPLIT-KEY
               INVALID KEY DISPLAY "START ERR"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY TXT
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY TXT
           CLOSE IFILE
           STOP RUN.
