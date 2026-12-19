      *>--- conformance-case
      *> id: SR-12_4_6_3_3-2
      *> rules: [SR-12.4.6.3.3-2]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR2 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DATA-FILE ASSIGN TO "APCOMMIT.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       I-O-CONTROL.
           APPLY COMMIT ON DATA-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  DATA-FILE.
       01  DATA-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT DATA-FILE
           MOVE "COMMITTED" TO DATA-REC
           WRITE DATA-REC
           COMMIT
           CLOSE DATA-FILE
           OPEN INPUT DATA-FILE
           READ DATA-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY DATA-REC
           END-READ
           CLOSE DATA-FILE
           DISPLAY "DONE"
           STOP RUN.
