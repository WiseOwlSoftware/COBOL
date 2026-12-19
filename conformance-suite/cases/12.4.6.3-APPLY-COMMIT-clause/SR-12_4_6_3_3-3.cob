      *>--- conformance-case
      *> id: SR-12_4_6_3_3-3
      *> rules: [SR-12.4.6.3.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR3 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-A WS-B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A                PIC X(5) VALUE 'AAAAA'.
       77  WS-B                PIC 9(3) VALUE 7.
       01  WS-B-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 'HELLO' TO WS-A
           ADD 5 TO WS-B
           COMMIT
           DISPLAY WS-A
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           STOP RUN.
