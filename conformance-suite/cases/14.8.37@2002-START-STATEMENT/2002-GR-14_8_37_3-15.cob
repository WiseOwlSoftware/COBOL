      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-15
      *> rules: [2002-GR-14.8.37.3-15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR15 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "STARTKIX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IDX-FILE.
       01 IDX-REC.
          05 IDX-KEY PIC X(4).
          05 IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A001" TO IDX-KEY
           MOVE "ONE " TO IDX-DATA
           WRITE IDX-REC
           MOVE "A003" TO IDX-KEY
           MOVE "THRE" TO IDX-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "A002" TO IDX-KEY
           START IDX-FILE
               INVALID KEY DISPLAY "INVALID A002"
               NOT INVALID KEY DISPLAY "FOUND A002"
           END-START
           MOVE "A003" TO IDX-KEY
           START IDX-FILE
               INVALID KEY DISPLAY "INVALID A003"
               NOT INVALID KEY DISPLAY "FOUND A003"
           END-START
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY IDX-REC
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
