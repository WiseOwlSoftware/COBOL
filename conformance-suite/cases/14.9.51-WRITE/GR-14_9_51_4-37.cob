      *>--- conformance-case
      *> id: GR-14_9_51_4-37
      *> rules: [GR-14.9.51.4-37, 2014-FMT-14.9.47.1,
      *>    2014-GR-14.9.47.3-34]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR37 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.51.4 GR37) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRKEY2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "WRKEYID2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "K001" TO IKEY
           MOVE "ALPHA" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "BAD WRITE 1"
           END-WRITE
           MOVE "K002" TO IKEY
           MOVE "BETA" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "BAD WRITE 2"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "K002" TO IKEY
           READ IFILE KEY IS IKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY
                   DISPLAY IKEY "-" FUNCTION TRIM(IDATA)
           END-READ
           CLOSE IFILE
           STOP RUN.
