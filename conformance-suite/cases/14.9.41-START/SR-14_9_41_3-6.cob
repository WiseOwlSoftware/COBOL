      *>--- conformance-case
      *> id: SR-14_9_41_3-6
      *> rules: [SR-14.9.41.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR6 (START statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTPK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "STARTPK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05  REC-KEY          PIC X(6).
           05  REC-KEY-R REDEFINES REC-KEY.
               10  KEY-PFX      PIC X(3).
               10  KEY-SFX      PIC X(3).
           05  REC-DATA         PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE
           MOVE "AAA001" TO REC-KEY
           MOVE "FIRST " TO REC-DATA
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           MOVE "BBB001" TO REC-KEY
           MOVE "SECOND" TO REC-DATA
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           MOVE "BBB002" TO REC-KEY
           MOVE "THIRD " TO REC-DATA
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           MOVE "CCC001" TO REC-KEY
           MOVE "FOURTH" TO REC-DATA
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE" END-WRITE
           CLOSE IX-FILE
           OPEN INPUT IX-FILE
           MOVE "BBB" TO KEY-PFX
           START IX-FILE KEY IS EQUAL TO KEY-PFX
               INVALID KEY DISPLAY "BAD START"
           END-START
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "BAD READ"
           END-READ
           DISPLAY REC-KEY " " REC-DATA
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "BAD READ"
           END-READ
           DISPLAY REC-KEY " " REC-DATA
           MOVE "BBB" TO KEY-PFX
           START IX-FILE KEY IS GREATER THAN KEY-PFX
               INVALID KEY DISPLAY "BAD START"
           END-START
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "BAD READ"
           END-READ
           DISPLAY REC-KEY " " REC-DATA
           CLOSE IX-FILE
           STOP RUN.
