      *>--- conformance-case
      *> id: SR-12_4_5_6_3-2
      *> rules: [SR-12.4.5.6.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.6.3 SR2 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDXF ASSIGN TO "ALTKEYF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-ID
               ALTERNATE RECORD KEY IS REC-NAME WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IDXF.
       01  IDX-REC.
           05 REC-ID   PIC X(3).
           05 REC-NAME PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDXF
           MOVE "001" TO REC-ID
           MOVE "CAROL" TO REC-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR 1" END-WRITE
           MOVE "002" TO REC-ID
           MOVE "ALICE" TO REC-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR 2" END-WRITE
           MOVE "003" TO REC-ID
           MOVE "BETTY" TO REC-NAME
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE ERR 3" END-WRITE
           CLOSE IDXF
           OPEN INPUT IDXF
           MOVE "A" TO REC-NAME
           START IDXF KEY IS NOT LESS THAN REC-NAME
               INVALID KEY DISPLAY "START ERR"
           END-START
           PERFORM 3 TIMES
               READ IDXF NEXT RECORD
                   AT END DISPLAY "EOF"
                   NOT AT END DISPLAY REC-ID " " REC-NAME
               END-READ
           END-PERFORM
           MOVE "BETTY" TO REC-NAME
           READ IDXF KEY IS REC-NAME
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "KEYED " REC-ID
           END-READ
           CLOSE IDXF
           STOP RUN.
