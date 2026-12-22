      *>--- conformance-case
      *> id: GR-12_4_5_13_4-1
      *> rules: [GR-12.4.5.13.4-1, 2014-FMT-12.4.4.12.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.13.4 GR1 (RELATIVE KEY clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELKEY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELKEYF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       01  WS-EOF PIC X VALUE "N".
       01  WS-KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE "ALPHA" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "W " WS-KEY-E
           MOVE "BRAVO" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "W " WS-KEY-E
           MOVE "CHARL" TO REL-REC
           WRITE REL-REC
           MOVE WS-KEY TO WS-KEY-E
           DISPLAY "W " WS-KEY-E
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ REL-FILE NEXT RECORD
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE WS-KEY TO WS-KEY-E
                       DISPLAY "R " WS-KEY-E " " REL-REC
               END-READ
           END-PERFORM
           CLOSE REL-FILE
           STOP RUN.
