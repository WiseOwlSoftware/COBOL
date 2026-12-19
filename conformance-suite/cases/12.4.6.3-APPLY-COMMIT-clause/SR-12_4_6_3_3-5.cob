      *>--- conformance-case
      *> id: SR-12_4_6_3_3-5
      *> rules: [SR-12.4.6.3.3-5]
      *> accept: {from: 2023}
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.4.6.3.3 SR5 (APPLY COMMIT clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. APCOMMIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           APPLY COMMIT ON WS-ITEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY WS-ITEM
           MOVE "WORLD" TO WS-ITEM
           DISPLAY WS-ITEM
           STOP RUN.
