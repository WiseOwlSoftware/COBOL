      *>--- conformance-case
      *> id: SR-12_4_3-1
      *> rules: [SR-12.4.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.3 SR1 (Input-output section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "IOSECT.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT  PIC XX.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-EOF   PIC X VALUE "N".
       01  WS-COUNT-E PIC X.
       PROCEDURE DIVISION.
           OPEN OUTPUT WORK-FILE
           DISPLAY "OPEN " WS-STAT
           MOVE "ALPHA" TO WORK-REC
           WRITE WORK-REC
           MOVE "BRAVO" TO WORK-REC
           WRITE WORK-REC
           CLOSE WORK-FILE
           OPEN INPUT WORK-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ WORK-FILE
                   AT END
                       MOVE "Y" TO WS-EOF
                   NOT AT END
                       ADD 1 TO WS-COUNT
                       DISPLAY WORK-REC
               END-READ
           END-PERFORM
           CLOSE WORK-FILE
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E
           STOP RUN.
