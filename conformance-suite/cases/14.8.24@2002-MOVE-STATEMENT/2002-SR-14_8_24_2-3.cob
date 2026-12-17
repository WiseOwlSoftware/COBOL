      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-3
      *> rules: [2002-SR-14.8.24.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR3 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVESR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC X(3) VALUE "RRR".
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("abc") TO C
           DISPLAY C
           STOP RUN.
