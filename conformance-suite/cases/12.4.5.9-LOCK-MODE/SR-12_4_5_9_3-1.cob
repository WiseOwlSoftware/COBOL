      *>--- conformance-case
      *> id: SR-12_4_5_9_3-1
      *> rules: [SR-12.4.5.9.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.5.9.3 SR1 (LOCK MODE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCKCMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       I-O-CONTROL.
           APPLY COMMIT ON F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "REC1" TO F1-REC
           WRITE F1-REC
           COMMIT
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY F1-REC
           END-READ
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
