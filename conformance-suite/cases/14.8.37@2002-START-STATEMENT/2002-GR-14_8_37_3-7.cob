      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-7
      *> rules: [2002-GR-14.8.37.3-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR7 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON REL-FILE.
       ERR-PARA.
           DISPLAY "READ " WS-STAT
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "AAAA" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBBB" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCCC" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO WS-KEY
           START REL-FILE KEY IS EQUAL TO WS-KEY
               INVALID KEY DISPLAY "START INVALID"
           END-START
           DISPLAY "START " WS-STAT
           READ REL-FILE NEXT RECORD
           DISPLAY "RECORD READ"
           CLOSE REL-FILE
           STOP RUN.
