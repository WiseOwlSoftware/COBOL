      *>--- conformance-case
      *> id: GR-14_9_41_4-14
      *> rules: [GR-14.9.41.4-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.4 GR14 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.41.4 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "STRTLEN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-LEN  PIC S9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "AB01" TO IKEY
           MOVE "ALPHA " TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "AB01" TO IKEY
           START IFILE KEY = IKEY WITH LENGTH WS-LEN
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "VALID " WS-STAT
           END-START
           MOVE "AB01" TO IKEY
           START IFILE KEY = IKEY WITH LENGTH 2 + 3
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "VALID " WS-STAT
           END-START
           MOVE "AB99" TO IKEY
           START IFILE KEY = IKEY WITH LENGTH 4 - 2
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "VALID " WS-STAT
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY IKEY
           END-READ
           CLOSE IFILE
           STOP RUN.
