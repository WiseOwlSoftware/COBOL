      *>--- conformance-case
      *> id: 2002-SR-8_3_1_2_2_2-3-legal
      *> rules: [2002-SR-8.3.1.2.2.2-3, 2014-SR-8.3.1.2.2.2-1,
      *>    2014-SR-8.3.1.2.2.2-3, 2002-SR-8.3.1.2.2.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.2.2 SR3 (Numeric literals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A        PIC 999.
       01 B        PIC 9.99.
       01 C        PIC -99.
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 1.5E+002 TO A
           MOVE A TO A-E
           DISPLAY A-E
           MOVE 2.5E-1 TO B
           DISPLAY B
           MOVE -1.2E001 TO C
           DISPLAY C
           STOP RUN.
