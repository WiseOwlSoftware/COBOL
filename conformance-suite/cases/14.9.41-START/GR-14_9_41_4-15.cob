      *>--- conformance-case
      *> id: GR-14_9_41_4-15
      *> rules: [GR-14.9.41.4-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.4 GR15 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "STARTKF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IKEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IKEY  PIC X(3).
           05 IDATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "010" TO IKEY
           MOVE "ALPHA" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           MOVE "020" TO IKEY
           MOVE "BRAVO" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           MOVE "030" TO IKEY
           MOVE "CHARL" TO IDATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "020" TO IKEY
           START IFILE
               INVALID KEY DISPLAY "START1 INVALID"
               NOT INVALID KEY DISPLAY "START1 OK"
           END-START
           READ IFILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY IKEY " " IDATA
           END-READ
           MOVE "015" TO IKEY
           START IFILE
               INVALID KEY DISPLAY "START2 INVALID"
               NOT INVALID KEY DISPLAY "START2 OK"
           END-START
           CLOSE IFILE
           STOP RUN.
