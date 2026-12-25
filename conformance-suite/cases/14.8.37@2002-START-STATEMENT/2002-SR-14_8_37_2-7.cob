      *>--- conformance-case
      *> id: 2002-SR-14_8_37_2-7
      *> rules: [2002-SR-14.8.37.2-7, 2014-SR-14.9.37.2-7,
      *>    2014-FMT-14.9.37.1, 2002-FMT-14.8.37.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.2 SR7: "Record-key-name-1 shall be specified
      *> with the SOURCE phrase in the RECORD KEY clause or in the
      *> ALTERNATE RECORD KEY clause in the file control entry for
      *> file-name-1." The key named in the START statement is the
      *> record-key-name SPLIT-KEY, which the RECORD KEY clause
      *> specifies with SOURCE IS K1 K2. The START finds the record
      *> whose two parts are AA and 02. A compiler that refuses the
      *> record-key-name, or that compares K1 alone, prints another
      *> line. The test 2002-SR-14_8_37_2-7-other-file holds the
      *> refusal: a record-key-name of another file.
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
