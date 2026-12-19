      *>--- conformance-case
      *> id: FMT-8_4_3_3_2
      *> rules: [FMT-8.4.3.3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.3.2 (Reference-modification). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-P PIC 9(2) VALUE 2.
       PROCEDURE DIVISION.
           DISPLAY WS-A(3:4)
           DISPLAY WS-A(7:)
           DISPLAY WS-A(WS-P:)
           DISPLAY WS-A(1:1)
           STOP RUN.
