      *>--- conformance-case
      *> id: SR-12_4_5_12_3-2
      *> rules: [SR-12.4.5.12.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.12.3 SR2 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "RKIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(8).
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT IDXF
           MOVE "A001" TO IDX-KEY
           MOVE "ALPHA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "B002" TO IDX-KEY
           MOVE "BETA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "C003" TO IDX-KEY
           MOVE "GAMMA" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "B002" TO IDX-KEY
           READ IDXF KEY IS IDX-KEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY
                   DISPLAY WS-ST
                   DISPLAY FUNCTION TRIM(IDX-DATA)
           END-READ
           CLOSE IDXF
           STOP RUN.
