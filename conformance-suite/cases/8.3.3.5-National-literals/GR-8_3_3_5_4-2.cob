      *>--- conformance-case
      *> id: GR-8_3_3_5_4-2
      *> rules: [GR-8.3.3.5.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.5.4 GR2 (National literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.5.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ALP    PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION DISPLAY-OF (N"ABC") TO WS-ALP
           DISPLAY WS-ALP
           STOP RUN.
