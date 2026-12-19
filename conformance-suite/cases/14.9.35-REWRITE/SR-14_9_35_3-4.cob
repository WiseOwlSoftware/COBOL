      *>--- conformance-case
      *> id: SR-14_9_35_3-4
      *> rules: [SR-14.9.35.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-32, A.3-35, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR4 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RWFILE ASSIGN TO "RWLOCK.DAT"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD RWFILE.
       01 RW-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT RWFILE
           MOVE "AAAAA" TO RW-REC
           WRITE RW-REC
           CLOSE RWFILE
           OPEN I-O RWFILE
           READ RWFILE
           MOVE "BBBBB" TO RW-REC
           REWRITE RW-REC
           DISPLAY WS-FS
           CLOSE RWFILE
           OPEN INPUT RWFILE
           READ RWFILE
           DISPLAY RW-REC
           CLOSE RWFILE
           STOP RUN.
