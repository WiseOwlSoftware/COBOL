      *>--- conformance-case
      *> id: 2002-SR-13_16_58_2-3-legal
      *> rules: [2002-SR-13.16.58.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-3, 2002-B.3-6]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR3 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USGBIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP USAGE BINARY.
          05 A PIC 9(4).
          05 B PIC S9(4).
       01 C PIC S9(5) COMPUTATIONAL.
       01 P PIC 9(3) PACKED-DECIMAL.
       01 D PIC 9(4).
       01 E PIC -9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 1234 TO A
           COMPUTE B = A - 2000
           COMPUTE C = A + 3
           COMPUTE P = 125 + 200
           MOVE A TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE B TO E
           DISPLAY E
           MOVE C TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE P TO D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
