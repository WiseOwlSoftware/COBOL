      *>--- conformance-case
      *> id: 2002-SR-12_3_4_5_2-5
      *> rules: [2002-SR-12.3.4.5.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.2 SR5 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: Each data-name-1 shall be contained within the
      *> first x bytes of the record; REC-ALT (bytes 6-10) is within 20.
      *> The test DISPLAYs WS-LEN, an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "ALTKEYF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS REC-KEY
               ALTERNATE RECORD KEY IS REC-ALT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           RECORD IS VARYING IN SIZE FROM 20 TO 40 CHARACTERS
               DEPENDING ON WS-LEN.
       01  REC.
           05 REC-KEY   PIC X(5).
           05 REC-ALT   PIC X(5).
           05 REC-FIX   PIC X(10).
           05 REC-EXTRA PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE SPACES TO REC
           MOVE "00001" TO REC-KEY
           MOVE "BBBBB" TO REC-ALT
           MOVE "SHORTREC01" TO REC-FIX
           MOVE 20 TO WS-LEN
           WRITE REC
               INVALID KEY DISPLAY "WRITE 1 FAILED"
           END-WRITE
           MOVE SPACES TO REC
           MOVE "00002" TO REC-KEY
           MOVE "AAAAA" TO REC-ALT
           MOVE "LONGREC-02" TO REC-FIX
           MOVE "EXTRA-DATA" TO REC-EXTRA
           MOVE 40 TO WS-LEN
           WRITE REC
               INVALID KEY DISPLAY "WRITE 2 FAILED"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "AAAAA" TO REC-ALT
           READ IFILE KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND AAAAA"
               NOT INVALID KEY
                   MOVE WS-LEN TO WS-LEN-E
                   DISPLAY REC-KEY " " REC-FIX " " WS-LEN-E
           END-READ
           MOVE "BBBBB" TO REC-ALT
           READ IFILE KEY IS REC-ALT
               INVALID KEY DISPLAY "NOT FOUND BBBBB"
               NOT INVALID KEY
                   MOVE WS-LEN TO WS-LEN-E
                   DISPLAY REC-KEY " " REC-FIX " " WS-LEN-E
           END-READ
           CLOSE IFILE
           STOP RUN.
