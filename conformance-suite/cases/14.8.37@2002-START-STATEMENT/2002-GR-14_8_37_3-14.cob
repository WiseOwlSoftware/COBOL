      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-14
      *> rules: [2002-GR-14.8.37.3-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR14 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "STLENIDX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 REC-KEY  PIC X(5).
           05 REC-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-N    PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "ABCDE" TO REC-KEY
           MOVE "DATA1" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "ABCXX" TO REC-KEY
           START IDXF KEY IS EQUAL TO REC-KEY WITH LENGTH WS-N
               INVALID KEY DISPLAY "LEN3 INVALID"
               NOT INVALID KEY DISPLAY "LEN3 OK"
           END-START
           DISPLAY "STATUS " WS-STAT
           START IDXF KEY IS EQUAL TO REC-KEY
               WITH LENGTH WS-N + 3
               INVALID KEY DISPLAY "LEN6 INVALID"
               NOT INVALID KEY DISPLAY "LEN6 OK"
           END-START
           DISPLAY "STATUS " WS-STAT
           START IDXF KEY IS EQUAL TO REC-KEY
               WITH LENGTH WS-N - 3
               INVALID KEY DISPLAY "LEN0 INVALID"
               NOT INVALID KEY DISPLAY "LEN0 OK"
           END-START
           DISPLAY "STATUS " WS-STAT
           CLOSE IDXF
           STOP RUN.
