      *>--- conformance-case
      *> id: SR-8_3_3_4_3-2
      *> rules: [SR-8.3.3.4.3-2, 2014-SR-8.3.1.2.3.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.3 SR2 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B"1010" TO FLAGS
           DISPLAY FLAGS
           IF FLAGS = B"1010"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           MOVE B"0110" TO FLAGS
           DISPLAY FLAGS
           STOP RUN.
