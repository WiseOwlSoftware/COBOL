      *>--- conformance-case
      *> id: SR-12_4_5_6_3-4
      *> rules: [SR-12.4.5.6.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.6.3 SR4 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the WEAK drafts (checked against the 2023 text,
      *> §2023:12.4.5.6.3 SR4) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKG"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS RK-REST
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  F-REC.
           05 REC-KEY.
              10 RK-1    PIC X(1).
              10 RK-REST PIC X(3).
           05 REC-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-I  PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE "A003" TO REC-KEY
           MOVE "D001" TO REC-DATA
           WRITE F-REC
           MOVE "B001" TO REC-KEY
           MOVE "D002" TO REC-DATA
           WRITE F-REC
           MOVE "C002" TO REC-KEY
           MOVE "D003" TO REC-DATA
           WRITE F-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE LOW-VALUES TO RK-REST
           START IDX-FILE KEY IS NOT LESS THAN RK-REST
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               READ IDX-FILE NEXT RECORD
               DISPLAY REC-KEY " " REC-DATA
           END-PERFORM
           MOVE "002" TO RK-REST
           READ IDX-FILE KEY IS RK-REST
           DISPLAY "BY ALT 002: " REC-KEY
           CLOSE IDX-FILE
           STOP RUN.
