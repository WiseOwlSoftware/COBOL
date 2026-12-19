      *>--- conformance-case
      *> id: SR-14_9_28_3-11
      *> rules: [SR-14.9.28.3-11]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.28.3 SR11 (PERFORM statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERFDECL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1DATA"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-P1.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "D1 " CNT-E.
       D-P2.
           ADD 1 TO CNT
           MOVE CNT TO CNT-E
           DISPLAY "D2 " CNT-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-P.
           PERFORM D-P1 THRU D-P2
           MOVE CNT TO CNT-E
           DISPLAY "DONE " CNT-E
           STOP RUN.
