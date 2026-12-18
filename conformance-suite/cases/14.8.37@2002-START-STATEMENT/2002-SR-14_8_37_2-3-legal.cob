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
      *> from the audit's draft, confirmed by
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
          05 IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "A001" TO IKEY
           MOVE "ONE" TO IDATA
           WRITE IREC
           MOVE "A003" TO IKEY
           MOVE "THREE" TO IDATA
           WRITE IREC
           MOVE "A005" TO IKEY
           MOVE "FIVE" TO IDATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "A002" TO IKEY
           START IFILE KEY IS >= IKEY
               INVALID KEY DISPLAY "INVALID 1"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 1"
           END-READ
           DISPLAY IKEY
           MOVE "A003" TO IKEY
           START IFILE KEY IS GREATER THAN IKEY
               INVALID KEY DISPLAY "INVALID 2"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 2"
           END-READ
           DISPLAY IKEY
           MOVE "A001" TO IKEY
           START IFILE KEY IS EQUAL TO IKEY
               INVALID KEY DISPLAY "INVALID 3"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 3"
           END-READ
           DISPLAY IKEY
           MOVE "A004" TO IKEY
           START IFILE KEY IS NOT LESS THAN IKEY
               INVALID KEY DISPLAY "INVALID 4"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF 4"
           END-READ
           DISPLAY IKEY
           MOVE "A005" TO IKEY
           START IFILE KEY IS > IKEY
               INVALID KEY DISPLAY "NO KEY"
           END-START
           CLOSE IFILE
           STOP RUN.
