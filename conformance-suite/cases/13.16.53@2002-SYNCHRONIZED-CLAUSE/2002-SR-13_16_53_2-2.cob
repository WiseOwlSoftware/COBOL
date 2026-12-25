      *>--- conformance-case
      *> id: 2002-SR-13_16_53_2-2
      *> rules: [2002-SR-13.16.53.2-2, 2014-SR-13.18.55.2-2,
      *>    2014-FMT-13.18.55.1, 2002-FMT-13.14.1, 2002-FMT-13.16.53.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:13.16.53.2 SR2 (SYNCHRONIZED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCABBR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC X(5) SYNC VALUE "HELLO".
       01  B-ITEM PIC 9(4) USAGE BINARY SYNC LEFT VALUE 1234.
       01  C-ITEM PIC 9(4) USAGE BINARY SYNCHRONIZED RIGHT
               VALUE 5678.
       01  B-ITEM-E PIC ZZZ9.
       01  C-ITEM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           DISPLAY A-ITEM
           MOVE B-ITEM TO B-ITEM-E
           DISPLAY B-ITEM-E
           MOVE C-ITEM TO C-ITEM-E
           DISPLAY C-ITEM-E
           STOP RUN.
