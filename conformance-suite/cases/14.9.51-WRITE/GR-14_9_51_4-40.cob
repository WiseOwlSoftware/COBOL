      *>--- conformance-case
      *> id: GR-14_9_51_4-40
      *> rules: [GR-14.9.51.4-40]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.4 GR40 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "ALTDUP.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-UNQ
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  IREC.
           05 R-KEY PIC X(4).
           05 R-ALT PIC X(4).
           05 R-UNQ PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE
           MOVE "C003ALT1U001" TO IREC
           WRITE IREC INVALID KEY DISPLAY "BAD1 " WS-STAT END-WRITE
           MOVE "A001ALT1U002" TO IREC
           WRITE IREC INVALID KEY DISPLAY "BAD2 " WS-STAT END-WRITE
           MOVE "B002ALT1U003" TO IREC
           WRITE IREC INVALID KEY DISPLAY "BAD3 " WS-STAT END-WRITE
           MOVE "D004ALT2U004" TO IREC
           WRITE IREC INVALID KEY DISPLAY "BAD4 " WS-STAT END-WRITE
           MOVE "E005ALT3U001" TO IREC
           WRITE IREC
               INVALID KEY DISPLAY "INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "WRITTEN " WS-STAT
           END-WRITE
           CLOSE IFILE
           OPEN INPUT IFILE
           MOVE "ALT1" TO R-ALT
           START IFILE KEY IS = R-ALT
               INVALID KEY MOVE "Y" TO WS-EOF
           END-START
           PERFORM UNTIL WS-EOF = "Y"
               READ IFILE NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF R-ALT = "ALT1"
                           DISPLAY R-KEY
                       ELSE
                           MOVE "Y" TO WS-EOF
                       END-IF
               END-READ
           END-PERFORM
           CLOSE IFILE
           STOP RUN.
