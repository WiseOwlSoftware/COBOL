      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-2
      *> rules: [2002-GR-13.16.58.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.58.3 GR2 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) USAGE DISPLAY VALUE 42.
       01 B PIC 9(3) USAGE BINARY VALUE 42.
       01 C PIC 9(3) USAGE PACKED-DECIMAL VALUE 42.
       01 R PIC 9(3) USAGE DISPLAY.
       PROCEDURE DIVISION.
           ADD A B C GIVING R
           DISPLAY R
           IF A = B AND B = C
               DISPLAY "EQUAL"
           END-IF
           MOVE C TO R
           DISPLAY R
           STOP RUN.
