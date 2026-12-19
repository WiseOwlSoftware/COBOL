      *>--- conformance-case
      *> id: SR-12_4_5_6_3-5
      *> rules: [SR-12.4.5.6.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.6.3 SR5 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEYV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "ALTKEYV.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS ALT-KEY WITH DUPLICATES.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           RECORD IS VARYING IN SIZE FROM 10 TO 30 CHARACTERS
               DEPENDING ON REC-LEN.
       01  IDX-REC.
           05  REC-KEY  PIC X(5).
           05  ALT-KEY  PIC X(5).
           05  REC-DATA PIC X(20).
       WORKING-STORAGE SECTION.
       01  REC-LEN PIC 99.
       01  REC-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE
           MOVE SPACES TO IDX-REC
           MOVE "A0001" TO REC-KEY
           MOVE "ZZZZZ" TO ALT-KEY
           MOVE 10 TO REC-LEN
           WRITE IDX-REC
           MOVE SPACES TO IDX-REC
           MOVE "A0002" TO REC-KEY
           MOVE "BBBBB" TO ALT-KEY
           MOVE "HELLO" TO REC-DATA
           MOVE 15 TO REC-LEN
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "BBBBB" TO ALT-KEY
           READ IDX-FILE KEY IS ALT-KEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY
                   DISPLAY REC-KEY
                   MOVE REC-LEN TO REC-LEN-E
                   DISPLAY REC-LEN-E
                   DISPLAY REC-DATA(1:5)
           END-READ
           MOVE "ZZZZZ" TO ALT-KEY
           READ IDX-FILE KEY IS ALT-KEY
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY
                   DISPLAY REC-KEY
                   MOVE REC-LEN TO REC-LEN-E
                   DISPLAY REC-LEN-E
           END-READ
           CLOSE IDX-FILE
           STOP RUN.
