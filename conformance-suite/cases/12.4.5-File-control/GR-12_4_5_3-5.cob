      *>--- conformance-case
      *> id: GR-12_4_5_3-5
      *> rules: [GR-12.4.5.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.3 GR5 (File control entry). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(3).
           05 IDX-DATA PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "BBB" TO IDX-KEY
           MOVE "SECND" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL" END-WRITE
           MOVE "CCC" TO IDX-KEY
           MOVE "THIRD" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL" END-WRITE
           MOVE "AAA" TO IDX-KEY
           MOVE "FIRST" TO IDX-DATA
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAIL" END-WRITE
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IDX-FILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY IDX-KEY " " IDX-DATA
               END-READ
           END-PERFORM
           MOVE "BBB" TO IDX-KEY
           READ IDX-FILE KEY IS IDX-KEY
               INVALID KEY DISPLAY "READ FAIL"
               NOT INVALID KEY DISPLAY IDX-KEY " " IDX-DATA
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
