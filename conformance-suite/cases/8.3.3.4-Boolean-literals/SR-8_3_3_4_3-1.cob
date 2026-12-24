      *>--- conformance-case
      *> id: SR-8_3_3_4_3-1
      *> rules: [SR-8.3.3.4.3-1, 2014-SR-8.3.1.2.3.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.4.3 SR1 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.4.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * Boolean literal well beyond trivial length, within 8,191
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BOOL-L PIC 1(48) USAGE DISPLAY.
       01  BOOL-L-E PIC X(48).
       PROCEDURE DIVISION.
           MOVE B"101010101010101010101010101010101010101010101010"
             TO BOOL-L
           MOVE BOOL-L TO BOOL-L-E
           DISPLAY BOOL-L-E
           STOP RUN.
