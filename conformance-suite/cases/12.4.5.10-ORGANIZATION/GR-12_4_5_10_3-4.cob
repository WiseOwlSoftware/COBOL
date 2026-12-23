      *>--- conformance-case
      *> id: GR-12_4_5_10_3-4
      *> rules: [GR-12.4.5.10.3-4, 2014-GR-12.4.4.9.2-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.10.3 GR4 (ORGANIZATION clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELORG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELORGF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-EOF PIC X VALUE "N".
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 3 TO WS-KEY
           MOVE "CCC" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 3 FAILED"
           END-WRITE
           MOVE 1 TO WS-KEY
           MOVE "AAA" TO REL-REC
           WRITE REL-REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ REL-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                       DISPLAY "END"
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-E
                       DISPLAY "KEY " WS-KEY-E " " REL-REC
               END-READ
           END-PERFORM
           MOVE 2 TO WS-KEY
           READ REL-FILE RECORD
               INVALID KEY DISPLAY "NO 0002"
               NOT INVALID KEY DISPLAY "FOUND 0002"
           END-READ
           MOVE 3 TO WS-KEY
           READ REL-FILE RECORD
               INVALID KEY DISPLAY "NO 0003"
               NOT INVALID KEY DISPLAY "FOUND 0003 " REL-REC
           END-READ
           CLOSE REL-FILE
           STOP RUN.
