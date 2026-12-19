      *>--- conformance-case
      *> id: SR-12_4_6_3_3-7
      *> rules: [SR-12.4.6.3.3-7]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR7 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * APPLY COMMIT names a record with no object reference.
      * Values set before COMMIT are kept after COMMIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-REC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  WS-NAME     PIC X(5).
           05  WS-COUNT    PIC 9(3).
       01  WS-COUNT-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO WS-NAME
           MOVE 42 TO WS-COUNT
           COMMIT
           DISPLAY WS-NAME
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY WS-COUNT-E
           STOP RUN.
