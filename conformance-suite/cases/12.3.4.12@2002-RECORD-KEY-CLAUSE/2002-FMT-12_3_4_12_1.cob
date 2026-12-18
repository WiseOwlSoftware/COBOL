      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_12_1
      *> rules: [2002-FMT-12.3.4.12.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.12.1 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "SPLITKEY"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FULLKEY SOURCE IS REC-B REC-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 REC-A      PIC X(3).
           05 REC-B      PIC X(3).
           05 REC-D      PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF        PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "AAA" TO REC-A
           MOVE "BBB" TO REC-B
           MOVE "SECOND" TO REC-D
           WRITE IDX-REC
           MOVE "ZZZ" TO REC-A
           MOVE "AAA" TO REC-B
           MOVE "FIRST" TO REC-D
           WRITE IDX-REC
           MOVE "MMM" TO REC-A
           MOVE "AAB" TO REC-B
           MOVE "MIDDLE" TO REC-D
           WRITE IDX-REC
           CLOSE IDXF
           OPEN INPUT IDXF
           PERFORM UNTIL WS-EOF = "Y"
               READ IDXF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY REC-D
               END-READ
           END-PERFORM
           MOVE "BBB" TO REC-B
           MOVE "AAA" TO REC-A
           MOVE SPACES TO REC-D
           READ IDXF KEY IS FULLKEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-D
           END-READ
           CLOSE IDXF
           STOP RUN.
