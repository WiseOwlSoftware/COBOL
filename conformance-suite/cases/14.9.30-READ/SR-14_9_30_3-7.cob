      *>--- conformance-case
      *> id: SR-14_9_30_3-7
      *> rules: [SR-14.9.30.3-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.30.3 SR7 (READ statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSREAD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS-FILE ASSIGN TO "LSREADT.TXT"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  LS-FILE.
       01  LS-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LS-FILE
           MOVE "ALPHA" TO LS-REC
           WRITE LS-REC
           MOVE "BRAVO" TO LS-REC
           WRITE LS-REC
           CLOSE LS-FILE
           OPEN INPUT LS-FILE
           READ LS-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY LS-REC
           END-READ
           READ LS-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY LS-REC
           END-READ
           READ LS-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY LS-REC
           END-READ
           CLOSE LS-FILE
           STOP RUN.
