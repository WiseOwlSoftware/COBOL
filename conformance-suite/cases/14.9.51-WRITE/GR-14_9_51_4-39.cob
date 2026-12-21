      *>--- conformance-case
      *> id: GR-14_9_51_4-39
      *> rules: [GR-14.9.51.4-39]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.4 GR39 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.51.4 GR39) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRTANY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "WRTANYF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(2).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           MOVE "30" TO IKEY
           MOVE "CHARL" TO IDATA
           WRITE IREC
           DISPLAY "WRITE 30 " WS-STAT
           MOVE "10" TO IKEY
           MOVE "ALPHA" TO IDATA
           WRITE IREC
           DISPLAY "WRITE 10 " WS-STAT
           MOVE "20" TO IKEY
           MOVE "BRAVO" TO IDATA
           WRITE IREC
           DISPLAY "WRITE 20 " WS-STAT
           CLOSE IFILE
           OPEN INPUT IFILE
           PERFORM UNTIL WS-EOF = "Y"
              READ IFILE NEXT RECORD
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY IKEY " " IDATA
              END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
