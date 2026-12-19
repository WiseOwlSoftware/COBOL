      *>--- conformance-case
      *> id: SR-14_9_49_3-4
      *> rules: [SR-14.9.49.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.49.3 SR4 (USE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DECLPERF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DECLF1"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01  WS-CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-PARA.
           ADD 1 TO WS-CNT
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "IN DECL " WS-CNT-E.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM D1-PARA
           PERFORM D1-PARA
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY "DONE " WS-CNT-E
           STOP RUN.
