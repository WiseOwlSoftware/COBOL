      *>--- conformance-case
      *> id: SR-8_8_3_2-1
      *> rules: [SR-8.8.3.2-1, SR-8.7.3-p1, SR-8.8.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.3.2 SR1 (Concatenation expressions). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if the operands are joined in another order, or a
      *> concatenation of literals of one class is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC X(6) VALUE "ABC" & "DEF".
       PROCEDURE DIVISION.
           DISPLAY W-A
           DISPLAY "GH" & "IJ"
           STOP RUN.
