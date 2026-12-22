      *>--- conformance-case
      *> id: GR-8_3_3_4_4-2
      *> rules: [GR-8.3.3.4.4-2, 2014-GR-8.3.1.2.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.3.3.4.4 GR2 (Boolean literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.3.3.4.4 GR2) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           MOVE B"1" TO FLAGS
           DISPLAY FLAGS
           IF FLAGS = B"1"
               DISPLAY "EQUAL"
           ELSE
               DISPLAY "NOT EQUAL"
           END-IF
           STOP RUN.
