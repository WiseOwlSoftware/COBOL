      *>--- conformance-case
      *> id: GR-12_4_5_12_4-2
      *> rules: [GR-12.4.5.12.4-2, GR-9.1.7.4-p4, DOC-A.3-40]
      *> accept: {from: 2023}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.12.4 GR2 (RECORD KEY clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPLITKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "SPLITKEY.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS SPLIT-K SOURCE IS R-B R-A.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 R-A    PIC X(2).
           05 R-B    PIC X(2).
           05 R-DATA PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "11" TO R-A
           MOVE "22" TO R-B
           MOVE "FIRST" TO R-DATA
           WRITE IREC
           MOVE "22" TO R-A
           MOVE "11" TO R-B
           MOVE "SECND" TO R-DATA
           WRITE IREC
           CLOSE IFILE
           OPEN INPUT IFILE
           READ IFILE NEXT RECORD
           DISPLAY R-DATA
           READ IFILE NEXT RECORD
           DISPLAY R-DATA
           CLOSE IFILE
           STOP RUN.
