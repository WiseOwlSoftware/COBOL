      *>--- conformance-case
      *> id: GR-12_4_5_6_4-4
      *> rules: [GR-12.4.5.6.4-4, 2014-FMT-12.4.4.1,
      *>    2014-GR-12.4.4.5.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.4 GR4 (ALTERNATE RECORD KEY clause). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "ALTDUPF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-ALT2
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 R-KEY  PIC X(4).
           05 R-ALT1 PIC X(4).
           05 R-ALT2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-CNT  PIC 9 VALUE 0.
       01  WS-EOF  PIC X VALUE "N".
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT IFILE
           MOVE "K001" TO R-KEY
           MOVE "SAME" TO R-ALT1
           MOVE "U001" TO R-ALT2
           WRITE IREC
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY DISPLAY "W1 OK"
           END-WRITE
           MOVE "K002" TO R-KEY
           MOVE "SAME" TO R-ALT1
           MOVE "U002" TO R-ALT2
           WRITE IREC
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY DISPLAY "W2 OK"
           END-WRITE
           MOVE "K003" TO R-KEY
           MOVE "OTHR" TO R-ALT1
           MOVE "U001" TO R-ALT2
           WRITE IREC
               INVALID KEY DISPLAY "W3 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "W3 OK"
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "SAME" TO R-ALT1
           START IFILE KEY IS = R-ALT1
               INVALID KEY DISPLAY "START FAIL"
                           MOVE "Y" TO WS-EOF
           END-START
           PERFORM UNTIL WS-EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF R-ALT1 = "SAME"
                           ADD 1 TO WS-CNT
                       ELSE
                           MOVE "Y" TO WS-EOF
                       END-IF
               END-READ
           END-PERFORM
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "COUNT " WS-CNT-E
           CLOSE IFILE
           STOP RUN.
