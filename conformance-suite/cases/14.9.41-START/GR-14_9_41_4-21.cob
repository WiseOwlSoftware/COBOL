      *>--- conformance-case
      *> id: GR-14_9_41_4-21
      *> rules: [GR-14.9.41.4-21, 2014-GR-14.9.37.3-21]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.4 GR21 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLAST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELFDAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-FS  PIC XX.
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE 1 TO WS-KEY
           MOVE "AAA" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBB" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCC" TO REL-REC
           WRITE REL-REC
           CLOSE RELF
           OPEN INPUT RELF
           MOVE 1 TO WS-KEY
           START RELF LAST
               INVALID KEY DISPLAY "START FAILED " WS-FS
               NOT INVALID KEY DISPLAY "START OK " WS-FS
           END-START
           READ RELF NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END
               MOVE WS-KEY TO WS-KEY-E
               DISPLAY REL-REC " " WS-KEY-E
           END-READ
           CLOSE RELF
           OPEN OUTPUT RELF
           CLOSE RELF
           OPEN INPUT RELF
           START RELF LAST
               INVALID KEY DISPLAY "INVALID " WS-FS
               NOT INVALID KEY DISPLAY "VALID " WS-FS
           END-START
           CLOSE RELF
           STOP RUN.
