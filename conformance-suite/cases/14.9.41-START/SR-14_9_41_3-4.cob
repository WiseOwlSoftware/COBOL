      *>--- conformance-case
      *> id: SR-14_9_41_3-4
      *> rules: [SR-14.9.41.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR4 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.41.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "STARTKIX"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY  PIC X(3).
           05 IX-TAB  PIC X(2) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "AAA" TO IX-KEY
           MOVE "A1" TO IX-TAB(1)
           MOVE "A2" TO IX-TAB(2)
           WRITE IX-REC
           MOVE "BBB" TO IX-KEY
           MOVE "B1" TO IX-TAB(1)
           MOVE "B2" TO IX-TAB(2)
           WRITE IX-REC
           CLOSE IXF
           OPEN INPUT IXF
           MOVE "AAB" TO IX-KEY
           START IXF KEY IS GREATER THAN OR EQUAL TO IX-KEY
               INVALID KEY DISPLAY "START FAILED"
               NOT INVALID KEY DISPLAY "START OK"
           END-START
           READ IXF NEXT RECORD
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY IX-KEY " " IX-TAB(2)
           CLOSE IXF
           STOP RUN.
