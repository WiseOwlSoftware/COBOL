      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_5_1
      *> rules: [2002-FMT-12.3.4.5.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.3.4.5.1 (ALTERNATE RECORD KEY clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Portability rule: never DISPLAY an unedited numeric item. Line
      *> 35 DISPLAYs WS-OK PIC 9, whose device form is the implementor's
      *> per 14.9.11.4 GR1; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "ALTKF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05 IX-KEY PIC X(3).
           05 IX-ALT PIC X(1).
           05 IX-DAT PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       01  WS-OK PIC 9 VALUE 0.
       01  WS-OK-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IXF
           MOVE "001XAAAA" TO IX-REC
           WRITE IX-REC
           IF WS-FS(1:1) = "0" ADD 1 TO WS-OK END-IF
           MOVE "002YBBBB" TO IX-REC
           WRITE IX-REC
           IF WS-FS(1:1) = "0" ADD 1 TO WS-OK END-IF
           MOVE "003XCCCC" TO IX-REC
           WRITE IX-REC
           IF WS-FS(1:1) = "0" ADD 1 TO WS-OK END-IF
           CLOSE IXF
           MOVE WS-OK TO WS-OK-E
           DISPLAY "WRITES OK " WS-OK-E
           OPEN INPUT IXF
           MOVE "Y" TO IX-ALT
           READ IXF KEY IS IX-ALT
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "Y KEY " IX-KEY " " IX-DAT
           END-READ
           MOVE "X" TO IX-ALT
           READ IXF KEY IS IX-ALT
               INVALID KEY DISPLAY "NOT FOUND"
               NOT INVALID KEY DISPLAY "X KEY " IX-KEY " " IX-DAT
           END-READ
           CLOSE IXF
           STOP RUN.
