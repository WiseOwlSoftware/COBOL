      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-12
      *> rules: [2002-GR-14.8.37.3-12, 2014-GR-14.9.37.3-12,
      *>    GR-14.9.41.4-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.37.3 GR12 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLAST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
           SELECT RELE ASSIGN TO "RELE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY2
               FILE STATUS IS WS-FS2.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REC-F PIC X(5).
       FD  RELE.
       01  REC-E PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-KEY2 PIC 9(4).
       01  WS-FS   PIC XX.
       01  WS-FS2  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RELF
           MOVE 2 TO WS-KEY
           MOVE "REC-2" TO REC-F
           WRITE REC-F
           MOVE 5 TO WS-KEY
           MOVE "REC-5" TO REC-F
           WRITE REC-F
           MOVE 3 TO WS-KEY
           MOVE "REC-3" TO REC-F
           WRITE REC-F
           CLOSE RELF
           OPEN INPUT RELF
           START RELF LAST
               INVALID KEY DISPLAY "START FAILED"
               NOT INVALID KEY DISPLAY "START OK"
           END-START
           READ RELF NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY REC-F
           END-READ
           CLOSE RELF
           OPEN OUTPUT RELE
           CLOSE RELE
           OPEN INPUT RELE
           START RELE LAST
               INVALID KEY DISPLAY "EMPTY INVALID KEY"
               NOT INVALID KEY DISPLAY "EMPTY FOUND"
           END-START
           CLOSE RELE
           STOP RUN.
