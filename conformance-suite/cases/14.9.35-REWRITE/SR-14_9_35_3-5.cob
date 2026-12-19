      *>--- conformance-case
      *> id: SR-14_9_35_3-5
      *> rules: [SR-14.9.35.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.3-32, A.3-35, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.35.3 SR5 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWCFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       I-O-CONTROL.
           APPLY COMMIT ON F.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(9).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
           OPEN OUTPUT F
           MOVE "OLDRECORD" TO F-REC
           WRITE F-REC
           COMMIT
           CLOSE F
           OPEN I-O F
           READ F
           DISPLAY F-REC
           MOVE "NEWRECORD" TO F-REC
           REWRITE F-REC
           DISPLAY WS-FS
           COMMIT
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY F-REC
           CLOSE F
           STOP RUN.
