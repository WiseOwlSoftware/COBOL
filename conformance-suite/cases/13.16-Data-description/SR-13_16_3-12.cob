      *>--- conformance-case
      *> id: SR-13_16_3-12
      *> rules: [SR-13.16.3-12]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR12 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SRC.
          05 S-A PIC X(3).
          05 S-B PIC 9(2).
       01 WS-TBL.
          05 T-ENTRY SAME AS WS-SRC OCCURS 2 TIMES.
       01 WS-LEN PIC 99.
       01  S-B-E1 PIC Z9.
       01  S-B-E2 PIC Z9.
       01  WS-LEN-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABC" TO S-A OF T-ENTRY (1)
           MOVE 3 TO S-B OF T-ENTRY (1)
           MOVE "XYZ" TO S-A OF T-ENTRY (2)
           MOVE 7 TO S-B OF T-ENTRY (2)
           MOVE S-B OF T-ENTRY (1) TO S-B-E1
           DISPLAY S-A OF T-ENTRY (1) S-B-E1
           MOVE S-B OF T-ENTRY (2) TO S-B-E2
           DISPLAY S-A OF T-ENTRY (2) S-B-E2
           MOVE FUNCTION LENGTH (WS-TBL) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
