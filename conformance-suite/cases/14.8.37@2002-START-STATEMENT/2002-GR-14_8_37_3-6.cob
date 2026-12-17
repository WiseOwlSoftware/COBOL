      *>--- conformance-case
      *> id: 2002-GR-14_8_37_3-6
      *> rules: [2002-GR-14.8.37.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.37.3 GR6 (START statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STARTT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "STARTTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-KEY PIC X(4).
           05 F-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "0001" TO F-KEY
           MOVE "AAAA" TO F-DATA
           WRITE F-REC
           MOVE "0005" TO F-KEY
           MOVE "BBBB" TO F-DATA
           WRITE F-REC
           CLOSE F
           OPEN INPUT F
           MOVE "0009" TO F-KEY
           START F KEY IS GREATER THAN F-KEY
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "NOT INVALID"
           END-START
           DISPLAY "AFTER 1"
           MOVE "0003" TO F-KEY
           START F KEY IS NOT LESS THAN F-KEY
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "NOT INVALID"
           END-START
           READ F NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F-KEY
           END-READ
           CLOSE F
           STOP RUN.
