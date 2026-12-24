      *>--- conformance-case
      *> id: SR-12_4_5_12_3-3
      *> rules: [SR-12.4.5.12.3-3, 2014-SR-12.4.4.11.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The rule is §2014:12.4.4.11.2 SR3 at 2014.
      *> §2023:12.4.5.12.3 SR3 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RKIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "B002" TO IDX-KEY
           MOVE "BRAVO" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           MOVE "A001" TO IDX-KEY
           MOVE "ALPHA" TO IDX-DATA
           WRITE IDX-REC
               INVALID KEY DISPLAY "WRITE FAILED"
           END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "A001" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "READ FAILED"
               NOT INVALID KEY DISPLAY IDX-DATA
           END-READ
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY IDX-KEY IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
