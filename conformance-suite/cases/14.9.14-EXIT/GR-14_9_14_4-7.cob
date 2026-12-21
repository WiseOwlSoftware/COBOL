      *>--- conformance-case
      *> id: GR-14_9_14_4-7
      *> rules: [GR-14.9.14.4-7]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.14.4 GR7 (EXIT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITSEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M1.
           PERFORM S1
           DISPLAY "D"
           STOP RUN.
       S1 SECTION.
       P1.
           DISPLAY "A"
           IF WS-X = 1
               EXIT SECTION
           END-IF
           DISPLAY "B".
       P2.
           DISPLAY "C".
       S2 SECTION.
       Q1.
           DISPLAY "E".
