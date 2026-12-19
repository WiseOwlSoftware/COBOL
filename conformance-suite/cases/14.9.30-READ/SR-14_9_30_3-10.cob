      *>--- conformance-case
      *> id: SR-14_9_30_3-10
      *> rules: [SR-14.9.30.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR10 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "IDXF.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS REC-ALT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  REC.
           05 REC-KEY  PIC XX.
           05 REC-ALT  PIC XX.
           05 REC-DATA PIC XXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "A1" TO REC-KEY
           MOVE "ZZ" TO REC-ALT
           MOVE "ONE" TO REC-DATA
           WRITE REC INVALID KEY DISPLAY "WRITE FAIL 1"
           END-WRITE
           MOVE "B2" TO REC-KEY
           MOVE "YY" TO REC-ALT
           MOVE "TWO" TO REC-DATA
           WRITE REC INVALID KEY DISPLAY "WRITE FAIL 2"
           END-WRITE
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "YY" TO REC-ALT
           READ IDXF KEY IS REC-ALT
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY REC-DATA
           END-READ
           MOVE "A1" TO REC-KEY
           READ IDXF KEY IS REC-KEY
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY REC-DATA
           END-READ
           CLOSE IDXF
           STOP RUN.
