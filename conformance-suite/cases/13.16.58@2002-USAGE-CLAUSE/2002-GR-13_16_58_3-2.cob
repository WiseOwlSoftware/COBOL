      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-2
      *> rules: [2002-GR-13.16.58.3-2, 2014-GR-13.18.60.3-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-3, 2002-B.3-6, 2014-A.3-9, 2014-A.3-17]
      *> source-format: fixed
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
       01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD A B C GIVING R
           MOVE R TO R-E
           DISPLAY R-E
           IF A = B AND B = C
               DISPLAY "EQUAL"
           END-IF
           MOVE C TO R
           MOVE R TO R-E
           DISPLAY R-E
           STOP RUN.
