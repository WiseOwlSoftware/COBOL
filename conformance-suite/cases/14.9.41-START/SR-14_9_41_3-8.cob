      *>--- conformance-case
      *> id: SR-14_9_41_3-8
      *> rules: [SR-14.9.41.3-8, 2014-SR-14.9.37.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR8 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXLEN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT IDX-FILE
           MOVE "AA01" TO IDX-KEY  MOVE "DATA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "AB01" TO IDX-KEY
           WRITE IDX-REC
           MOVE "AB02" TO IDX-KEY
           WRITE IDX-REC
           MOVE "AC01" TO IDX-KEY
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "ABZZ" TO IDX-KEY
           START IDX-FILE KEY = IDX-KEY WITH LENGTH 2
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY
                   READ IDX-FILE NEXT RECORD
                       AT END DISPLAY "EOF 1"
                       NOT AT END DISPLAY IDX-KEY
                   END-READ
           END-START
           MOVE "ABZZ" TO IDX-KEY
           START IDX-FILE KEY > IDX-KEY WITH LENGTH 2
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY
                   READ IDX-FILE NEXT RECORD
                       AT END DISPLAY "EOF 2"
                       NOT AT END DISPLAY IDX-KEY
                   END-READ
           END-START
           CLOSE IDX-FILE
           STOP RUN.
