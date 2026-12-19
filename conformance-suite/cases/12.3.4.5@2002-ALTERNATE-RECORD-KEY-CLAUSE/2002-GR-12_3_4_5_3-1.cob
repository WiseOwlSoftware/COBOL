      *>--- conformance-case
      *> id: 2002-GR-12_3_4_5_3-1
      *> rules: [2002-GR-12.3.4.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.3 GR1 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: GR1: the clause specifies an alternate record key
      *> for the file. READ KEY IS R-NAME and START KEY EQUAL R-NAME
      *> retrieve records by it without ordering distinct values; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "ALTKF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-ID
               ALTERNATE RECORD KEY IS R-NAME.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 R-ID   PIC X(3).
           05 R-NAME PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "001" TO R-ID
           MOVE "CHARLIE" TO R-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           MOVE "002" TO R-ID
           MOVE "ALPHA" TO R-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           MOVE "003" TO R-ID
           MOVE "BRAVO" TO R-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERROR"
           END-WRITE
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "BRAVO" TO R-NAME
           READ IDXF KEY IS R-NAME
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY DISPLAY R-ID
           END-READ
           MOVE "CHARLIE" TO R-NAME
           READ IDXF KEY IS R-NAME
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY DISPLAY R-ID
           END-READ
           MOVE "DELTA" TO R-NAME
           READ IDXF KEY IS R-NAME
               INVALID KEY DISPLAY "NOTFOUND"
               NOT INVALID KEY DISPLAY R-ID
           END-READ
           MOVE "ALPHA" TO R-NAME
           START IDXF KEY IS EQUAL TO R-NAME
               INVALID KEY DISPLAY "START FAILED"
           END-START
           READ IDXF NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY R-ID
           END-READ
           CLOSE IDXF
           STOP RUN.
