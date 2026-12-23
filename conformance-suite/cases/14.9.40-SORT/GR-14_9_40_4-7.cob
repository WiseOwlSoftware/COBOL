      *>--- conformance-case
      *> id: GR-14_9_40_4-7
      *> rules: [GR-14.9.40.4-7, GR-14.5.1-p4, SR-14.5.3.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR7 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTPAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO "SPIN.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT OUT-FILE ASSIGN TO "SPOUT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SORT-FILE ASSIGN TO "SPWRK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE.
       01  IN-REC PIC X(3).
       FD  OUT-FILE.
       01  OUT-REC.
           05 OUT-KEY  PIC X(3).
           05 OUT-TAIL PIC X(3).
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY  PIC X(3).
           05 SORT-TAIL PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN-FILE
           MOVE "BBB" TO IN-REC
           WRITE IN-REC
           MOVE "AAA" TO IN-REC
           WRITE IN-REC
           CLOSE IN-FILE
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               USING IN-FILE GIVING OUT-FILE
           OPEN INPUT OUT-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ OUT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       IF OUT-TAIL = SPACES
                           DISPLAY OUT-KEY " PADDED"
                       ELSE
                           DISPLAY OUT-KEY " NOT PADDED"
                       END-IF
               END-READ
           END-PERFORM
           CLOSE OUT-FILE
           STOP RUN.
