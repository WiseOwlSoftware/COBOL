      *>--- conformance-case
      *> id: 2002-GR-13_16_58_3-4
      *> rules: [GR-13.18.60.4-4, 2002-GR-13.16.58.3-4, 2014-DOC-A.3-9,
      *>    2014-GR-13.18.60.3-4, 2002-FMT-14.8.2.1]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR4 (USAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2023:13.18.60.4 GR4 keeps the rule: the item has room for the
      *> range of its PICTURE. Fails if a nine is lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B4 PIC 9(4) USAGE BINARY.
       01 B9 PIC 9(9) USAGE BINARY.
       01 B18 PIC 9(18) USAGE BINARY.
       01  B4-E PIC ZZZ9.
       01  B9-E PIC ZZZZZZZZ9.
       01  B18-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE 9999 TO B4
           MOVE 999999999 TO B9
           ADD 999999999999999998 1 GIVING B18
           MOVE B4 TO B4-E
           DISPLAY B4-E
           MOVE B9 TO B9-E
           DISPLAY B9-E
           MOVE B18 TO B18-E
           DISPLAY B18-E
           STOP RUN.
