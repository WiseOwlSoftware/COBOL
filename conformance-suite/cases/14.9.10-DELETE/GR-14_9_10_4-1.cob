      *>--- conformance-case
      *> id: GR-14_9_10_4-1
      *> rules: [GR-14.9.10.4-1]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.4 GR1 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:14.9.10.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "DELTSTF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-KEY PIC X.
          05 F-DATA PIC X(3).
       WORKING-STORAGE SECTION.
       01 WS-STAT PIC XX.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "1" TO F-KEY
           MOVE "ONE" TO F-DATA
           WRITE F-REC
           MOVE "2" TO F-KEY
           MOVE "TWO" TO F-DATA
           WRITE F-REC
           MOVE "3" TO F-KEY
           MOVE "THR" TO F-DATA
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           MOVE "2" TO F-KEY
           DELETE F RECORD
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "DELETED " WS-STAT
           END-DELETE
           CLOSE F
           OPEN INPUT F
           PERFORM UNTIL WS-EOF = "Y"
               READ F NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY F-KEY " " F-DATA
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
