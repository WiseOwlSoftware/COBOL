      *>--- conformance-case
      *> id: FMT-8_8_3_1
      *> rules: [FMT-8.8.3.1, SR-8.7.3-p1, SR-8.8.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.3.1 (Concatenation expressions). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if an operand is dropped or the operands are joined in
      *> another order, or the operator between two spaces is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONCAT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "AB" & "CD" & "EF".
       01 WS-B PIC X(4) VALUE "12" & "34".
       PROCEDURE DIVISION.
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY "GH" & "IJ"
           STOP RUN.
