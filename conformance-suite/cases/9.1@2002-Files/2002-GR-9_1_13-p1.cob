      *>--- conformance-case
      *> id: 2002-GR-9_1_13-p1
      *> rules: [2002-GR-9.1.13-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.13 p1 (Files). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IKFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 IK-KEY  PIC X(4).
           05 IK-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "K001" TO IK-KEY
           MOVE "ORIGINAL" TO IK-DATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE1 INVALID"
               NOT INVALID KEY DISPLAY "WRITE1 OK"
           END-WRITE
           MOVE "K001" TO IK-KEY
           MOVE "REPLACED" TO IK-DATA
           WRITE IREC
               INVALID KEY DISPLAY "WRITE2 INVALID"
               NOT INVALID KEY DISPLAY "WRITE2 OK"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "K001" TO IK-KEY
           READ IFILE
               INVALID KEY DISPLAY "READ1 INVALID"
               NOT INVALID KEY DISPLAY "DATA " IK-DATA
           END-READ
           READ IFILE NEXT RECORD
               AT END DISPLAY "NO MORE RECORDS"
               NOT AT END DISPLAY "EXTRA " IK-KEY
           END-READ
           MOVE "K999" TO IK-KEY
           READ IFILE
               INVALID KEY DISPLAY "READ2 INVALID"
               NOT INVALID KEY DISPLAY "READ2 OK"
           END-READ
           CLOSE IFILE
           STOP RUN.
