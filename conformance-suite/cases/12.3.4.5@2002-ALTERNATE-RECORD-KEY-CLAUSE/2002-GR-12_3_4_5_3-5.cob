      *>--- conformance-case
      *> id: 2002-GR-12_3_4_5_3-5
      *> rules: [2002-GR-12.3.4.5.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.3 GR5 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: GR5: the byte positions of ALT-KEY in REC-A are
      *> keys for REC-B as well. S1 depends on the alternate-key order
      *> of 'N' against MMMM, AAAA and ZZZZ in the native collating
      *> sequence; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEYT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS ALT-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  REC-A.
           05 REC-KEY   PIC X(4).
           05 ALT-KEY   PIC X(4).
           05 A-DATA    PIC X(8).
       01  REC-B.
           05 B-K1      PIC X(4).
           05 B-K2      PIC X(4).
           05 B-DATA    PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-STAT      PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "0001" TO B-K1
           MOVE "ZZZZ" TO B-K2
           MOVE "FIRST" TO B-DATA
           WRITE REC-B
           MOVE "0002" TO B-K1
           MOVE "MMMM" TO B-K2
           MOVE "SECOND" TO B-DATA
           WRITE REC-B
           MOVE "0003" TO B-K1
           MOVE "AAAA" TO B-K2
           MOVE "THIRD" TO B-DATA
           WRITE REC-B
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE SPACES TO REC-B
           MOVE "MMMM" TO B-K2
           READ IDX-FILE KEY IS ALT-KEY
               INVALID KEY DISPLAY "R1 INVALID"
               NOT INVALID KEY DISPLAY "R1 " B-K1
           END-READ
           MOVE SPACES TO REC-B
           MOVE "AAAA" TO B-K2
           START IDX-FILE KEY IS = ALT-KEY
               INVALID KEY DISPLAY "S1 INVALID"
               NOT INVALID KEY
                   READ IDX-FILE NEXT RECORD
                       AT END DISPLAY "S1 END"
                       NOT AT END DISPLAY "S1 " B-K1
                   END-READ
           END-START
           CLOSE IDX-FILE
           STOP RUN.
