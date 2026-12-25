      *>--- conformance-case
      *> id: 2002-GR-8_3_1_2_2_2-5
      *> rules: [2002-GR-8.3.1.2.2.2-5, 2014-GR-8.3.1.2.2-p1,
      *>    2014-GR-8.3.1.2.2.2-5, 2002-GR-8.3.1.2.2-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.2.2 GR5 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 999.
       01 B PIC 9.99.
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 1.5E+2 TO A
           MOVE A TO A-E
           DISPLAY A-E
           MOVE 2.5E-1 TO B
           DISPLAY B
           STOP RUN.
