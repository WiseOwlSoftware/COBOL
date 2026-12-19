      *>--- conformance-case
      *> id: SR-14_9_27_3-7
      *> rules: [SR-14.9.27.3-7]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.27.3 SR7 (OPEN statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APPCMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "CMTFILE"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       I-O-CONTROL.
           APPLY COMMIT ON F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           DISPLAY "OPEN " WS-FS
           MOVE "COMMITTED" TO F1-REC
           WRITE F1-REC
           COMMIT
           CLOSE F1
           OPEN INPUT F1
           DISPLAY "OPEN " WS-FS
           READ F1
           DISPLAY F1-REC
           CLOSE F1
           STOP RUN.
