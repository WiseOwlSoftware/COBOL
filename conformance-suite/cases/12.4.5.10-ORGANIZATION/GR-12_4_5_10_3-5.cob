      *>--- conformance-case
      *> id: GR-12_4_5_10_3-5
      *> rules: [GR-12.4.5.10.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.10.3 GR5 (ORGANIZATION clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXORGF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 REC-KEY  PIC X(3).
           05 REC-DATA PIC X(7).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "BBB" TO REC-KEY
           MOVE "BRAVO" TO REC-DATA
           WRITE IDX-REC
           MOVE "AAA" TO REC-KEY
           MOVE "ALPHA" TO REC-DATA
           WRITE IDX-REC
           MOVE "CCC" TO REC-KEY
           MOVE "CHARLIE" TO REC-DATA
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "BBB" TO REC-KEY
           READ IDX-FILE
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-KEY " " REC-DATA
           END-READ
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "END"
               NOT AT END DISPLAY REC-KEY " " REC-DATA
           END-READ
           MOVE "AAA" TO REC-KEY
           READ IDX-FILE
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY REC-KEY " " REC-DATA
           END-READ
           MOVE "ZZZ" TO REC-KEY
           READ IDX-FILE
               INVALID KEY DISPLAY "ZZZ NOT FOUND"
               NOT INVALID KEY DISPLAY REC-KEY " " REC-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
