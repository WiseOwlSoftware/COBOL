      *>--- conformance-case
      *> id: SR-14_9_27_3-6
      *> rules: [SR-14.9.27.3-6]
      *> accept: {from: 2023}
      *> requires: [A.3-33]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.27.3 SR6 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOREWND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "NRWFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE WITH NO REWIND
           MOVE "ALPHA" TO SEQ-REC
           WRITE SEQ-REC
           MOVE "BRAVO" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE WITH NO REWIND
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           READ SEQ-FILE
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY SEQ-REC
           END-READ
           CLOSE SEQ-FILE
           STOP RUN.
