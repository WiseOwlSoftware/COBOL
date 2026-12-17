      *>--- conformance-case
      *> id: 2002-SR-12_3_4_12_2-1
      *> rules: [2002-SR-12.3.4.12.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.12.2 SR1 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RKQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "RKQUAL.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KEY-FLD OF REC-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  REC-A.
           05  KEY-FLD   PIC X(4).
           05  DATA-FLD  PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  KEY-FLD   PIC X(4) VALUE "WSKY".
       PROCEDURE DIVISION.
           OPEN OUTPUT IDX-FILE
           MOVE "K001" TO KEY-FLD OF REC-A
           MOVE "FIRSTREC" TO DATA-FLD
           WRITE REC-A
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE SPACES TO REC-A
           MOVE "K001" TO KEY-FLD OF REC-A
           READ IDX-FILE
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "FOUND " DATA-FLD
           END-READ
           CLOSE IDX-FILE
           DISPLAY KEY-FLD OF WS-REC
           STOP RUN.
