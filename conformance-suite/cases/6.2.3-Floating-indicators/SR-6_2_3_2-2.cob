      *>--- conformance-case
      *> id: SR-6_2_3_2-2
      *> rules: [SR-6.2.3.2-2, GR-6.2.3.1-T1.1, 2002-SR-6.1.2.1-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR2 (Floating indicators). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOATCMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1. *> initial value
       01  X-E PIC X.
       PROCEDURE DIVISION.
           ADD 2 *> addend, comment between operands
               TO X.
           MOVE X TO X-E
           DISPLAY X-E *> shows the sum
           DISPLAY "A*>B" *> indicator inside literal is data
           STOP RUN.
