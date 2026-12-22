      *>--- conformance-case
      *> id: GR-8_3_3_4_4-3
      *> rules: [GR-8.3.3.4.4-3, 2014-GR-8.3.1.2.3.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.4 GR3 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FLAGS   PIC 1(4) USAGE DISPLAY.
       01  BITS    PIC 1(6) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B"1010" TO FLAGS
           DISPLAY FLAGS
           MOVE B"011001" TO BITS
           DISPLAY BITS
           IF FLAGS = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           IF FLAGS = B"0101"
               DISPLAY "WRONG"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
