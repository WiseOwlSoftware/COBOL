      *>--- conformance-case
      *> id: SR-14_9_10_3-1
      *> rules: [SR-14.9.10.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.10.3 SR1 (DELETE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELF ASSIGN TO "DELRELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  RELF.
       01  REL-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
           OPEN OUTPUT RELF
           MOVE 1 TO WS-KEY
           MOVE "AAA" TO REL-REC
           WRITE REL-REC
           MOVE 2 TO WS-KEY
           MOVE "BBB" TO REL-REC
           WRITE REL-REC
           MOVE 3 TO WS-KEY
           MOVE "CCC" TO REL-REC
           WRITE REL-REC
           CLOSE RELF
           OPEN I-O RELF
           MOVE 2 TO WS-KEY
           DELETE RELF RECORD
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "DELETED"
           END-DELETE
           CLOSE RELF
           OPEN INPUT RELF
           PERFORM UNTIL WS-EOF = "Y"
               READ RELF NEXT RECORD
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY REL-REC
               END-READ
           END-PERFORM
           CLOSE RELF
           STOP RUN.
