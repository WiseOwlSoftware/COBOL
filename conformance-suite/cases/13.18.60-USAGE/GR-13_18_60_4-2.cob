      *>--- conformance-case
      *> id: GR-13_18_60_4-2
      *> rules: [GR-13.18.60.4-2, GR-13.3-p1, 2014-GR-13.18.60.3-2]
      *> accept: {from: 2014}
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR2 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-DISP PIC S9(4) USAGE DISPLAY VALUE 123.
       01 A-BIN  PIC S9(4) USAGE BINARY VALUE 123.
       01 A-PACK PIC S9(4) USAGE PACKED-DECIMAL VALUE 123.
       01 R1 PIC 9(4).
       01 R2 PIC 9(4).
       01 R3 PIC 9(4).
       01  R1-E PIC ZZZ9.
       01  R2-E PIC ZZZ9.
       01  R3-E PIC ZZZ9.
       PROCEDURE DIVISION.
           ADD 1 TO A-DISP A-BIN A-PACK
           MOVE A-DISP TO R1
           MOVE A-BIN TO R2
           MOVE A-PACK TO R3
           MOVE R1 TO R1-E
           DISPLAY R1-E
           MOVE R2 TO R2-E
           DISPLAY R2-E
           MOVE R3 TO R3-E
           DISPLAY R3-E
           IF A-DISP = A-BIN AND A-BIN = A-PACK
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
