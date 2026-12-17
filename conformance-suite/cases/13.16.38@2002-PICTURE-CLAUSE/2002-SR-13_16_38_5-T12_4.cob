      *>--- conformance-case
      *> id: 2002-SR-13_16_38_5-T12_4
      *> rules: [2002-SR-13.16.38.5-T12.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.5 Table 12 row 4 (PICTURE clause). A refusal:
      *> the rule forbids line 5 of the program below, and WiseOwl
      *> refuses it at 2002 with COBOL1935 there; a compiler that
      *> accepts it fails. Placed from the confirmation pass's redraft
      *> (WEAK original) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-POS PIC B+9999.
       PROCEDURE DIVISION.
           MOVE 123 TO WS-POS
           DISPLAY WS-POS
           STOP RUN.
